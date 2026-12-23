echo "=== etcd listening on ==="
ss -lntp | grep -E ':(2379|2380)' || echo "ETCD_NOT_LISTENING"
echo "=== etcd endpoint health ==="
etcdctl --endpoints=http://192.168.45.10:2379 endpoint health 2>&1 | head -3
echo "=== etcd errors in journal ==="
journalctl -u etcd --no-pager -n 6 2>&1 | tail -6
echo "=== who references etcd? ==="
grep -rln "2379\|etcd" /etc/neutron /etc/nova /etc/glance /etc/cinder /etc/placement 2>/dev/null | head -10
echo "=== horizon local_settings location ==="
ls /etc/openstack-dashboard/ 2>&1 | head
grep -rn "OPENSTACK_HOST" /etc/openstack-dashboard/local_settings 2>/dev/null | head -2
