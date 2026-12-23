echo "=== keystone unit real name ==="
systemctl list-unit-files 2>/dev/null | grep -iE 'keystone|httpd' 
grep -n "Listen 5000\|WSGIScriptAlias\|keystone" /etc/httpd/conf.d/wsgi-keystone.conf 2>/dev/null | head -3
echo "=== nova.conf .45 lines ==="
grep -n "192\.168\.45\." /etc/nova/nova.conf
echo "=== metadata_agent .45 lines ==="
grep -n "192\.168\.45\.\|nova_metadata_host" /etc/neutron/metadata_agent.ini
echo "=== openstack.cnf ==="
cat /etc/my.cnf.d/openstack.cnf
echo "=== neutron ml2 mechanism_driver + bridge ==="
grep -nE "^(mechanism_drivers|tenant_network_types|type_drivers)" /etc/neutron/plugins/ml2/ml2_conf.ini
echo "=== existing ifcfg for bridge? ==="
ls /etc/sysconfig/network-scripts/ | head -20
