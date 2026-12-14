# 01 · Linux networking

How does a packet leave one isolated network stack and reach another? Build the path one component at a time. No cluster is required.

| Lab | What to look for |
|---|---|
| [1 · Namespaces](namespaces/) | A local address visible in only one stack |
| [2 · Virtual Ethernet](veth/) | An IPv4 neighbor entry after a ping |
| [3 · Bridges](bridges/) | A learned MAC address on a switch port |
| [4 · Routing](routing/) | A successful route lookup followed by a failed ping |

## Prepare a disposable Linux VM

Use a recent Ubuntu or Debian VM with root access and kernel support for network namespaces, veth and bridges. Run from the repository root. Review [common.sh](common.sh) and each lab before running as root.

```bash
sudo apt-get update
sudo apt-get install iproute2 iputils-ping procps gawk
uname -r
ip -V
sudo ip netns list
```

## Run the sequence

```bash
set -e
for lab in namespaces veth bridges routing; do
    sudo bash "01-linux-networking/$lab/lab.sh"
done
sudo ip netns list
```

Expect four PASS lines and the same namespace names as before. The routing exercise deliberately drops one round of pings. For a command trace, add -x after bash.

## Work through individual commands

Each walkthrough also runs interactively. From the repository root start a fresh shell for **one lab at a time**.

```bash
sudo bash
source 01-linux-networking/common.sh
```

Paste the numbered blocks in order. The helper assigns unique names to A, B, C and the hub using the shell PID. It creates namespaces with `new_ns`, assigns addresses and raises links with `address`, and sends two numeric pings with `probe`. The shell exits on errors. Run `exit` when finished.

## Cleanup and troubleshooting

The exit trap removes the namespaces created during the run, including their interfaces and routes. After a forced kill, compare `sudo ip netns list` with your baseline. For each leftover name printed by this run, check `sudo ip netns pids NAME` and remove the unused namespace with `sudo ip netns delete NAME`.

If mounting /run/netns fails, check that you are on a VM with namespace privileges. If link creation reports an unsupported device type, check the guest kernel for veth and bridge support.

## Field notes

Record the kernel and iproute2 versions, your prediction, the line of output that changed your mind and one follow-up experiment. Keep example output separate from measurements.

Read more in [network_namespaces(7)](https://man7.org/linux/man-pages/man7/network_namespaces.7.html) and the [Kubernetes networking model](https://kubernetes.io/docs/concepts/services-networking/).
