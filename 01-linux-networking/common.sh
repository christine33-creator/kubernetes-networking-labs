# Sourced by the four lab scripts.
set -euo pipefail
(( EUID == 0 )) || { echo "Run with sudo on a Linux VM" >&2; exit 1; }
for tool in ip ping grep; do
    command -v "$tool" >/dev/null || { echo "Missing $tool" >&2; exit 1; }
done

created=()
cleanup() {
    local ns
    for ns in "${created[@]}"; do
        ip netns delete "$ns" || echo "Check leftover namespace $ns" >&2
    done
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
new_ns() {
    ip netns add "$1"
    created+=("$1")
    echo "Created $1"
}
a=knl-$$-a
b=knl-$$-b
c=knl-$$-c
hub=knl-$$-hub

# Give one end of a link an IPv4 address and enable it.
address() {
    ip -n "$1" addr add "$3" dev "$2"
    ip -n "$1" link set "$2" up
}
probe() {
    ip netns exec "$1" ping -n -c 2 -W 2 "$2"
}
