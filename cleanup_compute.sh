nmcli -f NAME,TYPE,DEVICE connection show
nmcli device disconnect ens34 2>/dev/null || true
ip addr flush dev ens34
nmcli connection add type ethernet ifname ens34 con-name ens34 ipv4.method disabled ipv6.method ignore --yes >/dev/null 2>&1 || true
nmcli connection up ens34 >/dev/null 2>&1 || true
sleep 2
systemctl restart neutron-linuxbridge-agent; sleep 2; systemctl is-active neutron-linuxbridge-agent
systemctl restart openstack-nova-compute; sleep 3; systemctl is-active openstack-nova-compute
systemctl restart openstack-cinder-volume; sleep 2; systemctl is-active openstack-cinder-volume
echo "=== FINAL ==="
ip -br addr
ip route
bridge link show
