#!/usr/bin/env bash
set -euo pipefail
echo "Original namespace"
ip -br link
unshare --net bash -eu -o pipefail <<'NS'
echo "Fresh namespace"
ip -br link
[[ $(ip -o link show | awk '{print $2}') == lo: ]]
ip link set dev lo up
echo "Loopback enabled"
ip -br link
ip -o link show up dev lo | grep -F 'lo:'
NS
echo "Back in the original namespace"
ip -br link
