# 01.2 · How does A find B?

Predict whether A will need a gateway to reach B.

```text
A  va 192.0.2.1/24 ═══ veth pair ═══ vb 192.0.2.2/24  B
```

## One exercise, two ways to run it

Complete the [setup](../README.md) first. Start in `~/kubernetes-networking-labs/01-linux-networking`. Keep the [command guide](../COMMANDS.md) open.

**Manual (recommended for learning).** Run these lines separately. Wait for the new root prompt before typing the second line.

```bash
sudo bash
source ./common.sh
```

If either command fails, stop here. The helper defines names and shortcuts. It creates no network devices yet. Stay in this shell for steps 1–3. Stop if a step fails and type `exit` to clean up the lab shell.

**Automatic (optional replay).** From your regular prompt in the same directory, this runs steps 1–3 and cleans up immediately. Skip this command if you are following along manually.

```bash
sudo bash veth/lab.sh
```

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
