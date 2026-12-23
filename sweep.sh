echo "=== active config refs to 192.168.45 (excluding backups) ==="
grep -rn "192\.168\.45\." /etc/hosts /etc/nova/nova.conf /etc/neutron /etc/cinder /etc/glance /etc/keystone /etc/placement /etc/my.cnf.d /etc/etcd /etc/openstack-dashboard/local_settings 2>/dev/null | grep -vE "\.(bak|orig|old)$" || echo CLEAN
echo "=== hostname still correct ==="
hostname
echo "=== provider mapping ==="
grep -n physical_interface_mappings /etc/neutron/plugins/ml2/linuxbridge_agent.ini
echo "=== mgmt iface ==="
ip -br addr show ens33
