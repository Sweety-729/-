source /root/admin-login 2>/dev/null
echo "=== token ==="
openstack token issue -f value -c id 2>&1 | head -2
echo "=== no stale .45 in endpoints ==="
openstack endpoint list -f value -c URL | grep -E "192\.168\.(45|20)\." ; echo "(above should be EMPTY = all hostname-based)"
echo "=== compute services ==="
openstack compute service list -f csv 2>&1 | head -8
echo "=== network agents ==="
openstack network agent list -f csv 2>&1 | head -8
echo "=== hypervisor ==="
openstack hypervisor list -f csv 2>&1 | head -5
echo "=== volume services ==="
openstack volume service list -f csv 2>&1 | head -5
echo "=== cells ==="
nova-manage cell_v2 list_cells 2>&1 | head -10
echo "=== nova-compute errors? ==="
tail -n 5 /var/log/nova/nova-compute.log 2>&1 | cut -c1-160
