cat > /root/rewire2.sh <<"EOS"
#!/bin/bash
exec >> /root/rewire2.log 2>&1
echo "START $(date)"
systemctl stop neutron-linuxbridge-agent
sleep 1
ip link set ens33 nomaster || echo "detach failed"
ip addr del 192.168.20.10/24 dev brq1d95064e-26 2>/dev/null || echo "not on bridge"
ip addr add 192.168.20.10/24 dev ens33
ip link set ens33 up
ip route replace default via 192.168.20.2 dev ens33
systemctl start neutron-linuxbridge-agent
sleep 4
echo "=== FINAL ==="
ip -br addr
ip route
bridge link show
echo "END $(date)"
EOS
chmod +x /root/rewire2.sh
rm -f /root/rewire2.log
setsid nohup /root/rewire2.sh >/dev/null 2>&1 < /dev/null &
echo LAUNCHED
