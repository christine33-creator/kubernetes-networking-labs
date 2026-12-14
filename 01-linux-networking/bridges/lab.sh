#!/usr/bin/env bash
source "$(dirname "$0")/../common.sh" || exit 1
command -v bridge >/dev/null

# 1. Build a switch in its own namespace.
new_ns "$hub"
ip -n "$hub" link add br0 type bridge
ip -n "$hub" link set br0 up

# 2. Wire each endpoint to a separate bridge port.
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

# 3. Send traffic and verify that B's MAC was learned on p2.
probe "$a" 192.0.2.2
probe "$a" 192.0.2.3
mac=$(ip -n "$b" -o link show eth0 | awk '{for(i=1;i<=NF;i++) if($i=="link/ether") print $(i+1)}')
[[ -n "$mac" ]]
bridge -n "$hub" fdb show br br0
bridge -n "$hub" fdb show dev p2 | grep -Fi "$mac"
echo "PASS: both peers replied and p2 learned B's MAC"
