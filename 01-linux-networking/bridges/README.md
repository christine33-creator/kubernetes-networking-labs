# 01.3 · Which port leads to B?

Can three endpoints talk through a bridge with no IP address of its own?

```text
A eth0 (.1) ── p1 ┐
B eth0 (.2) ── p2 ├── br0 in hub
C eth0 (.3) ── p3 ┘
Subnet 192.0.2.0/24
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
sudo bash bridges/lab.sh
```

## 1. Build a switch in its own namespace

```bash
new_ns "$hub"
ip -n "$hub" link add br0 type bridge
ip -n "$hub" link set br0 up
```

br0 is an Ethernet switch. The hub needs no IPv4 address to forward frames.

## 2. Wire each endpoint to a separate bridge port

```bash
attach() {
    new_ns "$1"
    ip -n "$hub" link add "p$2" type veth peer name eth0
    ip -n "$hub" link set eth0 netns "$1"
    ip -n "$hub" link set "p$2" master br0
    ip -n "$hub" link set "p$2" up
    address "$1" eth0 "192.0.2.$2/24"
}
attach "$a" 1
attach "$b" 2
attach "$c" 3
bridge -n "$hub" fdb show br br0
```

Each wire connects eth0 to one port. The forwarding database (FDB) may already contain permanent or multicast entries.

## 3. Send traffic and verify that B's MAC was learned on p2

```bash
probe "$a" 192.0.2.2
probe "$a" 192.0.2.3
mac=$(ip -n "$b" -o link show eth0 | awk '{for(i=1;i<=NF;i++) if($i=="link/ether") print $(i+1)}')
[[ -n "$mac" ]]
bridge -n "$hub" fdb show br br0
bridge -n "$hub" fdb show dev p2 | grep -Fi "$mac"
echo "PASS: both peers replied and p2 learned B's MAC"
```

Look for B’s MAC on p2. The bridge learns from the source MAC on incoming frames. A broadcast ARP request can reach all ports, while a known unicast reply goes to the learned port.

## Troubleshooting

If a peer is missing, run `bridge -n "$hub" link show` and check that its port belongs to br0 and is forwarding.

## Kubernetes connection

A bridge-based CNI can connect multiple local Pods through node-side veth ports. Other plugins use routing or eBPF. A bridge alone does not explain cross-node connectivity.

## Try it and clean up

Compare A’s neighbor table with the FDB. Which one maps an IP to a MAC and which maps a MAC to a port?

Type `exit` in the interactive shell to release the namespaces. The script cleans up automatically. Verify with `sudo ip netns list`.
