echo "=== horizon key settings ==="
grep -nE "OPENSTACK_HOST|CACHES|LOCATION|ALLOWED_HOSTS|OPENSTACK_KEYSTONE_URL" /etc/openstack-dashboard/local_settings | head -8
echo "=== nova logs where? ==="
ls /var/log/nova/ 2>&1 | head -5
grep -n "^log_dir" /etc/nova/nova.conf
echo "=== journal for nova-compute ==="
journalctl -u openstack-nova-compute --no-pager -n 4 2>&1 | tail -4 | cut -c1-150
echo "=== dashboard reachable ==="
curl -s -o /dev/null -w "http_code=%{http_code}\n" http://localhost/ 2>&1
