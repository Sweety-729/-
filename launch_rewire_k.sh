cat > /root/rewire_k.sh <<"EOS"
#!/bin/bash
exec >> /root/rewire_k.log 2>&1
echo "START $(date)"
sed -i "s|^physical_interface_mappings=provider:ens33\$|physical_interface_mappings=provider:ens34|" /etc/neutron/plugins/ml2/linuxbridge_agent.ini
grep -n physical_interface_mappings /etc/neutron/plugins/ml2/linuxbridge_agent.ini
nmcli connection modify ens33 ipv4.method manual ipv4.addresses 192.168.20.133/24 ipv4.gateway 192.168.20.2 ipv4.dns 192.168.20.2
sed -i "s|^BOOTPROTO=dhcp\$|BOOTPROTO=none|" /etc/sysconfig/network-scripts/ifcfg-ens33
printf "IPADDR=192.168.20.133\nPREFIX=24\nGATEWAY=192.168.20.2\nDNS1=192.168.20.2\n" >> /etc/sysconfig/network-scripts/ifcfg-ens33
systemctl stop neutron-linuxbridge-agent
sleep 1
ip link set ens33 nomaster || echo "ens33 not slaved (ok)"
ip addr flush dev brq1d95064e-26 2>/dev/null || true
systemctl start neutron-linuxbridge-agent
sleep 4
nmcli connection up ens33 >/dev/null 2>&1 || true
echo "=== FINAL ==="
ip -br addr
ip route
bridge link show
echo "END $(date)"
EOS
chmod +x /root/rewire_k.sh
rm -f /root/rewire_k.log
setsid nohup /root/rewire_k.sh >/dev/null 2>&1 < /dev/null &
echo LAUNCHED
