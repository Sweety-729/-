source /root/admin-login 2>/dev/null
echo "=== agents ==="
openstack network agent list -f csv 2>&1 | head -8
echo "=== compute svc ==="
openstack compute service list -f csv 2>&1 | head -6
echo "=== stale .45 refs? ==="
grep -rl "192\.168\.45\." /etc/nova /etc/neutron /etc/cinder /etc/glance /etc/keystone /etc/placement /etc/openstack-dashboard /etc/my.cnf.d /etc/hosts 2>/dev/null || echo NONE
echo "=== bridge ports ==="
bridge link show
echo "=== mgmt plane ping to computer ==="
ping -c 2 -W 2 computer 2>&1 | tail -2
