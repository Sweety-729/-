source /root/admin-login 2>/dev/null
echo "=== cleanup stale instances/ports ==="
openstack server delete VM_host 2>&1 | head -2 || true
sleep 6
openstack port list -f csv 2>&1 | head -8
echo "=== boot selftest ==="
openstack server create --image cirros-0.6.3 --flavor m1.tiny --network vm-network --wait selftest-vm 2>&1 | tail -12
echo "=== state ==="
openstack server show selftest-vm -f csv 2>&1 | grep -E "OS-EXT-IPS|addresses|status|host" | head -6
