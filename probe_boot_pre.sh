source /root/admin-login 2>/dev/null
echo "=== images ==="
openstack image list -f csv 2>&1 | head -5
echo "=== flavors ==="
openstack flavor list -f csv 2>&1 | head -6
echo "=== networks/subnets ==="
openstack network list -f csv; openstack subnet list -f csv
echo "=== security groups ==="
openstack security group list -f csv 2>&1 | head -4
echo "=== keypairs ==="
openstack keypair list -f csv 2>&1 | head -3
echo "=== servers (leftover?) ==="
openstack server list -f csv 2>&1 | head -5
