source /root/admin-login 2>/dev/null
openstack server delete selftest-vm 2>&1 | head -1
sleep 8
echo "=== servers ==="
openstack server list -f csv 2>&1 | head -5
echo "=== ports (router port should remain) ==="
openstack port list -f csv 2>&1 | head -6
echo "=== FINAL HEALTH ==="
openstack compute service list -f value -c "Binary" -c "Host" -c "State" 2>&1
openstack network agent list -f value -c "Agent Type" -c "Host" -c "Alive" 2>&1
openstack hypervisor list -f csv 2>&1 | head -3
echo "=== mgmt IPs ==="
ip -br addr show ens33
hostname
