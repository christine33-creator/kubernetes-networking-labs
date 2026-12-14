# Network namespaces

Which interfaces does a new namespace inherit?

## One host, two network stacks

```text
Linux VM
├── original network namespace    lo + VM interfaces
└── temporary network namespace   lo only (down → up)
```

On a Linux VM with Bash, iproute2 and util-linux, inspect the script and run `sudo bash lab.sh` from this directory. Record `uname -r` and `ip -V` for comparison.

The script prints the original interfaces, starts a shell in a fresh network namespace and checks that only loopback exists. Watch for the UP flag after the link changes. Loopback can show UNKNOWN as its operational state even when enabled.

A normal Pod also has a network namespace shared by its containers. A networking plugin typically adds connectivity beyond loopback. What would you need to add to reach a second namespace?

## Cleanup and troubleshooting

The temporary namespace disappears when its final process exits. The original interfaces stay unchanged. If unshare reports “Operation not permitted”, use a Linux VM where root can create network namespaces. Restricted containers often disallow this operation.

Next experiment: [connect two namespaces](../veth/).
