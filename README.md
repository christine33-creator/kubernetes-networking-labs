# Kubernetes Networking Labs

Follow a packet from a Linux network namespace to a Kubernetes Service. Each exercise asks one question you can answer with evidence.

## Start here

Start with the [Linux setup](01-linux-networking/) and [command guide](01-linux-networking/COMMANDS.md). Then open [Lab 1](01-linux-networking/namespaces/). Follow the README manually or use lab.sh for an automated replay of the same exercise.

## Learning path

| Module | Exercise | Status |
|---|---|---|
| 01 | [Network namespaces](01-linux-networking/namespaces/) | Script available |
| 01 | [Virtual Ethernet](01-linux-networking/veth/) | Script available |
| 01 | [Linux bridges](01-linux-networking/bridges/) | Script available |
| 01 | [Routing](01-linux-networking/routing/) | Script available |
| 02 | [Container Network Interface](02-container-networking/cni/) | Planned |
| 02 | [Pod networking](02-container-networking/pod-networking/) | Planned |
| 03 | [iptables](03-kube-proxy/iptables/) | Planned |
| 03 | [IPVS](03-kube-proxy/ipvs/) | Planned |
| 03 | [nftables](03-kube-proxy/nftables/) | Planned |
| 04 | [CoreDNS](04-dns/coredns/) | Planned |
| 04 | [NodeLocal DNSCache](04-dns/nodelocal-dns/) | Planned |
| 04 | [UDP connection tracking](04-dns/conntrack/) | Planned |
| 05 | [Cilium](05-ebpf/cilium/) | Planned |
| 05 | [Hubble](05-ebpf/hubble/) | Planned |
| 06 | [NetworkPolicy](06-network-policy/) | Planned |
| 07 | [Gateway API](07-gateway-api/) | Planned |
| 08 | [Load balancing](08-load-balancing/) | Planned |
| 09 | [Dual-stack networking](09-dual-stack/) | Planned |
| 10 | [Topology-aware routing](10-topology-aware-routing/) | Planned |

## Research notes

Use the [benchmark template](benchmarks/) to record measurements and the [upstream tracker](upstream-contributions/) to connect findings to open questions. Remove credentials and private infrastructure details before sharing logs.
