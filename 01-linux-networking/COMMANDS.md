# Reading Linux networking commands

Start with these three read-only commands. You can run them from any directory without sudo.

```bash
uname -r
ip -V
ip -br link
```

| Command | How to read it | What to look for |
|---|---|---|
| `uname -r` | Ask Linux for system information. Lowercase r selects the running kernel release. | A release string such as `6.8.0-52-generic`. |
| `ip -V` | Run the iproute2 networking tool. Capital V prints its version. | A line beginning with `ip utility`. The tool and the kernel have separate versions. |
| `ip -br link` | Show network interfaces in brief format. | One row per interface, including `lo` (loopback). |

Options belong to the command that reads them. For example, `uname -r` reports a release while `ip -r` requests name resolution. Capitalization matters. Try `ip link help` or `man ip` for more detail. Press q to leave the manual.

## Decode one line

```text
ip   -n "$a"       -br      addr
│    │             │        └─ show IP addresses on interfaces
│    │             └────────── use a compact display
│    └──────────────────────── look inside namespace A
└───────────────────────────── run the networking tool
```

Read this as “show me a short list of addresses inside A.” Without `-n "$a"`, you inspect your current network namespace. A must already exist. Compare `ip -br link` and `ip -br addr` to see the difference between a device and the addresses assigned to it.

## Getting into and out of the lab

| Expression | Meaning |
|---|---|
| `cd`, `pwd`, `ls` | Change directory, print the current directory, list files. The tilde means your home directory. |
| `sudo apt-get update` | Refresh the package catalog as administrator. |
| `sudo apt-get install …` | Install named packages. iproute2 supplies ip and bridge, iputils-ping supplies ping, procps supplies sysctl and gawk processes text. |
| `sudo bash` | Start a separate administrator shell. Check with `id -u`. Root prints 0. |
| `source ./common.sh` | Load helper functions into the current Bash shell. The dot and slash mean the current folder. Load once per fresh lab shell. |
| `sudo bash namespaces/lab.sh` | Start a separate privileged process to run the entire exercise and clean up. |
| `exit` | Leave the current shell. Use this only inside the manual lab shell. Its exit trap removes the lab namespaces. |

## What the shortcuts do

The [helper file](common.sh) uses the shell process ID (`$$`) to build names like `knl-1234-a`. Bash replaces `"$a"` with that name. Quotes keep the name together as one argument. The examples below explain the walkthrough. Running both a shortcut and its expansion would repeat the same operation.

| Shortcut | Equivalent operation |
|---|---|
| `new_ns "$a"` | Run `ip netns add "$a"` and remember A for cleanup. |
| `address "$a" va 192.0.2.1/24` | Add the address to device va in A, then bring va up. |
| `probe "$a" 192.0.2.2` | Run `ip netns exec "$a" ping -n -c 2 -W 2 192.0.2.2`. Inside A, display numeric addresses, send two echo requests and use a two-second reply timeout. |

## Network operations

| Syntax | Meaning |
|---|---|
| `ip netns list`, `ip netns exec NAME COMMAND` | List named network namespaces or run a program inside one. |
| `ip link set lo up` | Enable loopback in the selected namespace. |
| `ip addr add 192.0.2.7/32 dev lo` | Assign a single IPv4 address to loopback. A /24 instead shares the first 24 bits as the network prefix. |
| `ip -4 addr show`, `ip -o link show` | Limit output to IPv4 or print one record per line. |
| `link add va type veth peer name vb` | Create a virtual Ethernet cable with ends va and vb. |
| `link set vb netns NAME` | Move vb into the named namespace. |
| `neigh show dev va` | Show neighbors learned through device va, including IP-to-MAC mappings. |
| `link set p1 master br0` | Attach port p1 to the bridge br0. |
| `bridge -n NAME fdb show` | Show the bridge forwarding database mapping Ethernet addresses to ports. |
| `route get DEST`, `route add PREFIX via GATEWAY` | Look up a path without sending a packet, or install a path through a next hop. |
| `sysctl -w net.ipv4.ip_forward=1` | Enable IPv4 forwarding. Run only inside the lab router as shown in the routing exercise. Zero disables it. |

## Reading the checks

- `$(...)` captures output. `other=$(...)` stores it in a variable.
- A vertical bar sends output to the next command. `wc -l` counts lines, `grep` finds matching text and `awk` extracts fields.
- `[[ ... -eq 1 ]]` tests whether a number equals one. `[[ $other != *192.0.2.7* ]]` checks that the address text is absent. Tests are usually silent. Immediately run `echo "$?"` to see the last status. Zero means success.
- `echo` prints a message. Automated scripts stop on failed checks. In manual mode inspect each result before continuing.
