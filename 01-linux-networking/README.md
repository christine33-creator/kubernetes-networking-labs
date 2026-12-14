# 01 · Linux networking

How does a packet leave one isolated network stack and reach another? Build the path one component at a time. No cluster is required.

| Lab | What to look for |
|---|---|
| [1 · Namespaces](namespaces/) | A local address visible in only one stack |
| [2 · Virtual Ethernet](veth/) | An IPv4 neighbor entry after a ping |
| [3 · Bridges](bridges/) | A learned MAC address on a switch port |
| [4 · Routing](routing/) | A successful route lookup followed by a failed ping |

## Start here

Each folder contains **one exercise**. Read its README.md for the manual steps or run its lab.sh to see the same steps executed automatically. The scripts share common.sh, which defines shortcuts and cleanup. Only load it by hand during a manual lab.

Use a disposable Linux VM. From your regular terminal, enter the module folder and check the environment. Adjust the path if you cloned elsewhere.

```bash
cd ~/kubernetes-networking-labs/01-linux-networking
uname -r
ip -V
ip -br link
```

These last three commands only display information. Read [what each word and flag means](COMMANDS.md). If the kernel release mentions Microsoft, you may be using WSL. A full Ubuntu VM is the simplest fallback if namespace or bridge operations fail.

On Ubuntu or Debian, install the required tools if missing. Record the existing namespace names before the lab. An empty list is fine.

```bash
sudo apt-get update
sudo apt-get install iproute2 iputils-ping procps gawk
sudo ip netns list
```

Open [Lab 1 · Namespaces](namespaces/). Use a fresh lab shell for each manual exercise. The prompt usually changes from `$` to `#` after `sudo bash`. Never type the prompt characters. Run only the lab commands in this elevated shell and type `exit` when finished.

## Cleanup and troubleshooting

The exit trap removes the namespaces created during the run, including their interfaces and routes. After a forced kill, compare `sudo ip netns list` with your baseline. For each leftover name printed by this run, check `sudo ip netns pids NAME` and remove the unused namespace with `sudo ip netns delete NAME`.

If mounting /run/netns fails, check that you are on a VM with namespace privileges. If link creation reports an unsupported device type, check the guest kernel for veth and bridge support.

## Field notes

Record the kernel and iproute2 versions, your prediction, the line of output that changed your mind and one follow-up experiment. Keep example output separate from measurements.

Read more in [network_namespaces(7)](https://man7.org/linux/man-pages/man7/network_namespaces.7.html) and the [Kubernetes networking model](https://kubernetes.io/docs/concepts/services-networking/).
