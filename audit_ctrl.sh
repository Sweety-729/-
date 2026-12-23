echo "=== C10 etcd ==="
systemctl is-active etcd 2>&1; systemctl is-enabled etcd 2>&1
grep -nE "^(ETCD_(ADVERTISE|LISTEN|INITIAL)|.*192\.168\.)" /etc/etcd/etcd.conf 2>/dev/null | head -8
echo "=== serial_console block (base_url line 132 context) ==="
sed -n '125,155p' /etc/nova/nova.conf
echo "=== vncserver_listen ==="
grep -nE "^(vncserver_listen|enabled_apis)" /etc/nova/nova.conf
echo "=== nova-metadata-api unit? ==="
systemctl list-unit-files 2>/dev/null | grep -i metadata-api || echo NO_METADATA_API_UNIT
ss -lntp | grep -E ':(8774|8775)\b' || echo "no 8775"
echo "=== oslo_utils patch present? ==="
grep -c constant_time_compare /usr/local/lib/python3.9/site-packages/oslo_utils/secretutils.py 2>&1
echo "=== selinux / firewalld ==="
getenforce 2>&1; systemctl is-active firewalld 2>&1
echo "=== chrony ==="
systemctl is-active chronyd 2>&1; grep -h "^pool\|^server" /etc/chrony.conf 2>/dev/null | head -3
echo "=== horizon host ==="
grep -nE "^(OPENSTACK_HOST|CACHES)" /etc/openstack-dashboard/local_settings 2>/dev/null | head -4
