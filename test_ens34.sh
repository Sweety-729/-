IF=ens34
ip addr add 192.168.20.250/24 dev $IF 2>/dev/null || true
ip link set $IF up
sleep 1
echo "=== ping .20.2 from ens34 ==="
ping -c 3 -W 2 -I ens34 192.168.20.2 2>&1 | tail -3
echo "=== ping host .20.1 ==="
ping -c 2 -W 2 -I ens34 192.168.20.1 2>&1 | tail -2
echo "=== arp table ==="
ip neigh show dev ens34
