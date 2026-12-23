echo "=== nova.conf ==="
grep -nE "^(my_ip|server_proxyclient_address|proxyclient_address|novncproxy_base_url|base_url|vncserver_listen)" /etc/nova/nova.conf
echo "=== linuxbridge ==="
grep -n physical_interface_mappings /etc/neutron/plugins/ml2/linuxbridge_agent.ini
echo "=== ifcfg-ens33 ==="
grep -H . /etc/sysconfig/network-scripts/ifcfg-ens33
echo "=== nmcli dev ==="
nmcli -t -f DEVICE,TYPE,STATE device
echo "=== nmcli con ==="
nmcli -f NAME,TYPE,DEVICE connection show
echo "=== ip route ==="
ip route
echo "=== rogue guard ==="
systemctl is-active dhcp-rogue-guard
systemctl is-enabled dhcp-rogue-guard 2>&1
echo "=== nft tables ==="
nft list tables 2>&1 | head -5
echo "=== resolv ==="
cat /etc/resolv.conf
echo "=== mem ==="
free -g | head -2
echo "=== services ==="
for s in openstack-nova-compute neutron-linuxbridge-agent openstack-cinder-volume httpd; do printf "%s=" "$s"; systemctl is-active "$s"; done
