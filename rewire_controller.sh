set -e
echo "=== remove test addr ==="
ip addr flush dev ens34 || true
echo "=== SAFETY: background watchdog restores mgmt on bridge if we lose reachability ==="
nohup bash -c 'sleep 150; if ! ip -o addr show dev ens33 | grep -q "192.168.20.10"; then ip link set ens33 nomaster 2>/dev/null; ip addr add 192.168.20.10/24 dev brq1d95064e-26 2>/dev/null; ip route replace default via 192.168.20.2 dev brq1d95064e-26 2>/dev/null; fi' >/root/watchdog.log 2>&1 &
echo WATCHDOG_PID=$!
echo "=== point provider mapping at ens34 ==="
sed -i 's|^physical_interface_mappings=provider:ens33$|physical_interface_mappings=provider:ens34|' /etc/neutron/plugins/ml2/linuxbridge_agent.ini
grep -n physical_interface_mappings /etc/neutron/plugins/ml2/linuxbridge_agent.ini
echo "=== delete stale NM bridge profile (Neutron owns brq) ==="
nmcli connection delete brq1d95064e-26 2>/dev/null || echo "no NM bridge profile"
echo "=== detach ens33 from Neutron bridge so it serves management only ==="
ip link set ens33 nomaster || echo "already detached"
echo "=== move mgmt IP from bridge onto ens33 ==="
# NOTE: do NOT flush the bridge wholesale -- it still carries 192.168.45.10 for the router port.
ip addr del 192.168.20.10/24 dev brq1d95064e-26 2>/dev/null || echo "mgmt not on bridge"
ip addr add 192.168.20.10/24 dev ens33
ip link set ens33 up
ip route replace default via 192.168.20.2 dev ens33
sleep 1
echo "=== result ==="
ip -br addr
echo "--- routes ---"; ip route
echo "--- bridge ports ---"; bridge link show
echo "STEP_DONE"
