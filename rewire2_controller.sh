set -x
echo "=== stop the self-inflicted churn: agent must reload provider mapping ==="
systemctl stop neutron-linuxbridge-agent
sleep 1
echo "=== detach ens33 from bridge while agent is down ==="
ip link set ens33 nomaster || echo "detach failed"
echo "=== move mgmt IP onto ens33 (keep bridge alive for qdhcp/qrouter taps) ==="
ip addr del 192.168.20.10/24 dev brq1d95064e-26 2>/dev/null || echo "not on bridge"
ip addr add 192.168.20.10/24 dev ens33
ip link set ens33 up
ip route replace default via 192.168.20.2 dev ens33
ip route add 192.168.20.0/24 dev ens33 scope link src 192.168.20.10 2>/dev/null || true
echo "=== start agent again; now it should enslave ens34 instead ==="
systemctl start neutron-linuxbridge-agent
sleep 4
set +x
echo "=== FINAL STATE ==="
ip -br addr
echo "--- routes ---"; ip route
echo "--- bridge ports ---"; bridge link show
echo "--- ssh reachable check ---"
ss -lntp | grep ':22' | head -2
