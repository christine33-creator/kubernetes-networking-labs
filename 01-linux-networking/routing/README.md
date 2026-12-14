# 01.4 · When is a route insufficient?

Will a successful route lookup guarantee an echo reply?

```text
A 192.0.2.2/24 ── left 192.0.2.1
                    router
B 198.51.100.2/24 ─ right 198.51.100.1
```

Follow the [VM setup](../README.md). From the repository root run the whole lab with

```bash
sudo bash 01-linux-networking/routing/lab.sh
```

For the walkthrough, start the [interactive shell](../README.md#work-through-individual-commands) first. Predict each result before running the block.

## 1. Give the router one interface on each subnet

```bash
new_ns "$a"
new_ns "$b"
new_ns "$hub"
ip -n "$hub" link add left type veth peer name va
ip -n "$hub" link set va netns "$a"
ip -n "$hub" link add right type veth peer name vb
ip -n "$hub" link set vb netns "$b"
address "$hub" left 192.0.2.1/24
address "$hub" right 198.51.100.1/24
address "$a" va 192.0.2.2/24
address "$b" vb 198.51.100.2/24
```

The router gets a connected route for each /24. Inspect both with `ip -n "$hub" route`.

## 2. Install both routes and verify each first hop

```bash
ip -n "$a" route add 198.51.100.0/24 via 192.0.2.1
ip -n "$b" route add 192.0.2.0/24 via 198.51.100.1
ip -n "$a" route get 198.51.100.2
probe "$a" 192.0.2.1
probe "$b" 198.51.100.1
```

Expect 198.51.100.2 via 192.0.2.1 dev va. Each endpoint can reach its gateway. B also needs a return route to A.

## 3. Change forwarding only inside the router namespace

```bash
ip netns exec "$hub" sysctl -w net.ipv4.ip_forward=0
if probe "$a" 198.51.100.2; then
    echo "Unexpected reply with forwarding disabled" >&2
    exit 1
else
    [[ $? -eq 1 ]] || exit 1
fi
ip netns exec "$hub" sysctl -w net.ipv4.ip_forward=1
probe "$a" 198.51.100.2
echo "PASS: traffic crossed the router only with forwarding enabled"
```

Expect 100% loss on the first remote probe and replies after forwarding is enabled. A chooses a next hop locally. The router makes a separate forwarding decision when the packet arrives.

## Troubleshooting

If the last ping fails, check `ip -n "$b" route get 192.0.2.2`. The reply should go via 198.51.100.1.

## Kubernetes connection

Routed Pod networks need a path in both directions. A node can know the destination Pod CIDR while another hop still drops traffic. This model omits overlay encapsulation and Service translation.

## Try it and clean up

Remove B’s return route and repeat the final ping. Which first-hop checks still succeed?

Type `exit` in the interactive shell to release the namespaces. The script cleans up automatically. Verify with `sudo ip netns list`.
