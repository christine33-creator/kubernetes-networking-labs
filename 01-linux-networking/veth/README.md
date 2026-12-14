# 01.2 · How does A find B?

Predict whether A will need a gateway to reach B.

```text
A  va 192.0.2.1/24 ═══ veth pair ═══ vb 192.0.2.2/24  B
```

Follow the [VM setup](../README.md). From the repository root run the whole lab with

```bash
sudo bash 01-linux-networking/veth/lab.sh
```

For the walkthrough, start the [interactive shell](../README.md#work-through-individual-commands) first. Predict each result before running the block.

## 1. Create both ends inside A and move the peer to B

```bash
new_ns "$a"
new_ns "$b"
ip -n "$a" link add va type veth peer name vb
ip -n "$a" link set vb netns "$b"
```

The two devices form one virtual cable. Check each end with ip -n "$a" -br link and ip -n "$b" -br link.

## 2. Assign two addresses on the same subnet

```bash
address "$a" va 192.0.2.1/24
address "$b" vb 192.0.2.2/24
ip -n "$a" route get 192.0.2.2
ip -n "$a" neigh show dev va
```

Expect 192.0.2.2 dev va src 192.0.2.1 with no via gateway. The IPv4 neighbor entry is usually absent before traffic.

## 3. Generate traffic and inspect the learned neighbor

```bash
probe "$a" 192.0.2.2
ip -n "$a" neigh show dev va | grep '192[.]0[.]2[.]2 lladdr'
ip -n "$b" link show vb
echo "PASS: A reached B and learned a neighbor"
```

Compare the lladdr value with vb’s link/ether address. ARP resolved B’s IPv4 address to the Ethernet destination used for the echo request.

## Troubleshooting

If the neighbor stays INCOMPLETE, check that both links are UP and both masks are /24.

## Kubernetes connection

Many CNI plugins put one veth end in the Pod and retain the other on the node. This exercise puts both ends in endpoint namespaces to isolate the cable itself.

## Try it and clean up

Lower vb and repeat the probe. Inspect carrier state on va.

Type `exit` in the interactive shell to release the namespaces. The script cleans up automatically. Verify with `sudo ip netns list`.
