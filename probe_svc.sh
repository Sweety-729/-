echo "=== real service states ==="
for s in openstack-nova-compute neutron-linuxbridge-agent openstack-cinder-volume httpd libvirtd; do printf "%-32s active=%s enabled=%s\n" "$s" "$(systemctl is-active $s 2>&1)" "$(systemctl is-enabled $s 2>&1)"; done
echo "=== nova-compute status ==="
systemctl status openstack-nova-compute --no-pager -n 6 2>&1 | head -20
echo "=== log files present ==="
ls -l /var/log/nova/ 2>&1 | head -8
ls -l /var/log/neutron/ 2>&1 | head -8
echo "=== can compute reach controller rabbit/mysql? ==="
timeout 5 bash -c 'cat < /dev/null > /dev/tcp/192.168.45.10/5672' 2>&1 && echo RABBIT_OK || echo RABBIT_FAIL
timeout 5 bash -c 'cat < /dev/null > /dev/tcp/192.168.45.10/3306' 2>&1 && echo MYSQL_OK || echo MYSQL_FAIL
