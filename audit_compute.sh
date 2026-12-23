echo "=== metadata_agent etcd usage ==="
grep -nE "^(auth_url|nova_metadata|metadata_proxy|etcd)" /etc/neutron/metadata_agent.ini
echo "=== is etcd referenced by neutron conf? ==="
grep -rn "etcd" /etc/neutron/neutron.conf /etc/neutron/*.ini 2>/dev/null | grep -v '^Binary' | head -5 || echo NO_ETCD_REF
echo "=== horizon location ==="
ls -d /usr/share/openstack-dashboard 2>/dev/null; find / -maxdepth 4 -name local_settings -path '*dashboard*' 2>/dev/null | head -3
python3 -c "import openstack_dashboard; print(openstack_dashboard.__file__)" 2>&1 | head -2
echo "=== httpd vhost for dashboard ==="
grep -rl "dashboard\|horizon" /etc/httpd/conf.d/ 2>/dev/null | head -3
echo "=== selinux/firewalld ==="
getenforce; systemctl is-active firewalld
echo "=== nova-compute log now ==="
tail -n 3 /var/log/nova/nova-compute.log 2>&1 | cut -c1-140
