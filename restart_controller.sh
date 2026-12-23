echo "=== restart infra ==="
systemctl restart mariadb && echo MARIADB_OK
sleep 2
systemctl is-active mariadb
ss -lntp | grep ':3306' || echo "NO_3306_LISTENER"
echo "=== rabbit + memcached ==="
systemctl restart rabbitmq-server; sleep 1; systemctl is-active rabbitmq-server
systemctl restart memcached; sleep 1; systemctl is-active memcached
echo "=== mysql auth check from localhost ==="
mysql -N -e "select 'nova_db_ok'; use nova; select count(*) as services from compute_node;" 2>&1 | head -4
echo "=== restart openstack control plane ==="
systemctl restart httpd; sleep 2; systemctl is-active httpd
for s in openstack-glance-api openstack-nova-api openstack-nova-scheduler openstack-nova-conductor openstack-nova-novncproxy openstack-nova-serialproxy neutron-server neutron-dhcp-agent neutron-metadata-agent neutron-linuxbridge-agent; do
  systemctl restart "$s" 2>/dev/null; printf "%-38s %s\n" "$s" "$(systemctl is-active $s 2>&1)"
done
echo "DONE_RESTART"
