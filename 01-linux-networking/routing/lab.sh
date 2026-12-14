#!/usr/bin/env bash
source "$(dirname "$0")/../common.sh" || exit 1
command -v sysctl >/dev/null

# 1. Give the router one interface on each subnet.
new_ns "$a"
new_ns "$b"
new_ns "$hub"
ip -n "$hub" link add left type veth peer name va
ip -n "$hub" link set va netns "$a"
ip -n "$hub" link add right type veth peer name vb
ip -n "$hub" link set vb netns "$b"
address "$hub" left 192.0.2.1/24
address "$hub" right 198.51.100.1/24
address "$a" va 192.0.2.2/24
address "$b" vb 198.51.100.2/24

# 2. Install both routes and verify each first hop.
ip -n "$a" route add 198.51.100.0/24 via 192.0.2.1
ip -n "$b" route add 192.0.2.0/24 via 198.51.100.1
ip -n "$a" route get 198.51.100.2
probe "$a" 192.0.2.1
probe "$b" 198.51.100.1

# 3. Change forwarding only inside the router namespace.
ip netns exec "$hub" sysctl -w net.ipv4.ip_forward=0
if probe "$a" 198.51.100.2; then
    echo "Unexpected reply with forwarding disabled" >&2
    exit 1
else
    [[ $? -eq 1 ]] || exit 1
fi
ip netns exec "$hub" sysctl -w net.ipv4.ip_forward=1
probe "$a" 198.51.100.2
echo "PASS: traffic crossed the router only with forwarding enabled"
