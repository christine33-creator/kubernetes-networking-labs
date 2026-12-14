# 01.1 · Whose loopback is it?

Can B see an address added to A even though both have an interface named lo?

```text
VM network stack
  ├─ A   lo  127.0.0.1 + 192.0.2.7
  └─ B   lo  127.0.0.1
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
sudo bash namespaces/lab.sh
```

## 1. Compare the VM with a fresh network stack

A network namespace gives processes a separate view of network devices, addresses and routes. First list the devices in your current environment. Then create A and list its devices. In `ip -n "$a" -br link`, **-n** selects A, **-br** means brief and **link** means interfaces. The last line checks that A has exactly one interface. A successful check prints nothing.

```bash
ip -br link
new_ns "$a"
ip -n "$a" -br link
[[ $(ip -n "$a" -o link show | wc -l) -eq 1 ]]
```

A starts with only lo, usually DOWN. The VM can have several other interfaces.

## 2. Enable loopback and add a local address

The loopback interface (`lo`) carries traffic back to the same network stack. Bring it up, assign one IPv4 address (`/32`), list addresses and ping that address twice. Predict whether these packets need a physical cable.

```bash
ip -n "$a" link set lo up
ip -n "$a" addr add 192.0.2.7/32 dev lo
ip -n "$a" -br addr
probe "$a" 192.0.2.7
```

Look for 192.0.2.7/32 and two replies. The destination is local, so no Ethernet frame leaves A.

## 3. Check a second namespace for the same address

Create B and bring up its loopback interface. Compare the two address lists. The last lines save B’s IPv4 output in `other` and check that it excludes A’s address. In manual mode the final echo is only a label. Verify the address lists yourself.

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
