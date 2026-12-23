echo "=== agents ==="
openstack network agent list -f table 2>&1 | head -12
echo "=== compute svc ==="
openstack compute service list -f csv 2>&1 | head -6
echo "=== stale .45 refs anywhere? ==="
grep -rl "192\.168\.45\." /etc/nova /etc/neutron /etc/cinder /etc/glance /etc/keystone /etc/placement /etc/openstack-dashboard /etc/my.cnf.d /etc/hosts 2>/dev/null || echo NONE
echo "=== bridge ports ==="
bridge link show
