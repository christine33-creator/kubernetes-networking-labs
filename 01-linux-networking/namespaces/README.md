# 01.1 · Whose loopback is it?

Can B see an address added to A even though both have an interface named lo?

```text
VM network stack
  ├─ A   lo  127.0.0.1 + 192.0.2.7
  └─ B   lo  127.0.0.1
```

Follow the [VM setup](../README.md). From the repository root run the whole lab with

```bash
sudo bash 01-linux-networking/namespaces/lab.sh
```

For the walkthrough, start the [interactive shell](../README.md#work-through-individual-commands) first. Predict each result before running the block.

## 1. Compare the VM with a fresh network stack

```bash
ip -br link
new_ns "$a"
ip -n "$a" -br link
[[ $(ip -n "$a" -o link show | wc -l) -eq 1 ]]
```

A starts with only lo, usually DOWN. The VM can have several other interfaces.

## 2. Enable loopback and add a local address

```bash
ip -n "$a" link set lo up
ip -n "$a" addr add 192.0.2.7/32 dev lo
ip -n "$a" -br addr
probe "$a" 192.0.2.7
```

Look for 192.0.2.7/32 and two replies. The destination is local, so no Ethernet frame leaves A.

## 3. Check a second namespace for the same address

```bash
new_ns "$b"
ip -n "$b" link set lo up
ip -n "$b" -br addr
other=$(ip -n "$b" -4 addr show)
[[ $other != *192.0.2.7* ]]
echo "PASS: the address belongs only to A among these two namespaces"
```

B has its own loopback address. The extra /32 is absent. A loopback state of UNKNOWN is normal when the UP flag is set.

## Troubleshooting

If the local ping fails, inspect `ip -n "$a" addr show lo` for UP and the /32.

## Kubernetes connection

Containers in a typical Pod share a network namespace. They can reach each other over localhost and compete for the same listening port. Separate Pods normally have separate loopback devices.

## Try it and clean up

Add the same /32 to B. Why can each namespace own it independently?

Type `exit` in the interactive shell to release the namespaces. The script cleans up automatically. Verify with `sudo ip netns list`.
