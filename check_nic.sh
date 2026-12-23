echo "=== links ==="
ip -br link
echo "=== addrs ==="
ip -br addr
echo "=== newest iface (no IP yet = the new one) ==="
ip -o link show | awk -F": " "{print $2}" | grep -vE "^(lo|tap|veth|brq|fl)" | sort
echo "=== mgmt still reachable ==="
ip route get 192.168.20.1
