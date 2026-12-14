# Check prerequisites before changing shell options or installing traps.
if (( EUID != 0 )); then
    echo "For manual mode, start sudo bash first, then source common.sh from 01-linux-networking." >&2
    return 1 2>/dev/null || exit 1
fi
for tool in ip ping grep; do
    if ! command -v "$tool" >/dev/null; then
        echo "Missing $tool. See the module setup." >&2
        return 1 2>/dev/null || exit 1
    fi
done
if [[ $- != *i* ]]; then
    set -euo pipefail
fi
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
