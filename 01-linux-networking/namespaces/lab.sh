#!/usr/bin/env bash
source "$(dirname "$0")/../common.sh" || exit 1

# 1. Compare the VM with a fresh network stack.
ip -br link
new_ns "$a"
ip -n "$a" -br link
[[ $(ip -n "$a" -o link show | wc -l) -eq 1 ]]

# 2. Enable loopback and add a local address.
ip -n "$a" link set lo up
ip -n "$a" addr add 192.0.2.7/32 dev lo
ip -n "$a" -br addr
probe "$a" 192.0.2.7

# 3. Check a second namespace for the same address.
new_ns "$b"
ip -n "$b" link set lo up
ip -n "$b" -br addr
other=$(ip -n "$b" -4 addr show)
[[ $other != *192.0.2.7* ]]
echo "PASS: the address belongs only to A among these two namespaces"
