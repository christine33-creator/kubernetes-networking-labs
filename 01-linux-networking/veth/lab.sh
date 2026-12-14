#!/usr/bin/env bash
source "$(dirname "$0")/../common.sh" || exit 1

# 1. Create both ends inside A and move the peer to B.
new_ns "$a"
new_ns "$b"
ip -n "$a" link add va type veth peer name vb
ip -n "$a" link set vb netns "$b"

# 2. Assign two addresses on the same subnet.
address "$a" va 192.0.2.1/24
address "$b" vb 192.0.2.2/24
ip -n "$a" route get 192.0.2.2
ip -n "$a" neigh show dev va

# 3. Generate traffic and inspect the learned neighbor.
probe "$a" 192.0.2.2
ip -n "$a" neigh show dev va | grep '192[.]0[.]2[.]2 lladdr'
ip -n "$b" link show vb
echo "PASS: A reached B and learned a neighbor"
