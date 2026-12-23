set -e
TS=$(date +%Y%m%d-%H%M%S)
BK=/root/migbak-$TS
mkdir -p "$BK"
cp -a /etc/hosts /etc/nova/nova.conf /etc/neutron/plugins/ml2/linuxbridge_agent.ini /etc/sysconfig/network-scripts "$BK"/ 2>/dev/null
echo "BACKUP_OK -> $BK"; ls "$BK"

cat > /etc/hosts <<'EOF'
127.0.0.1   localhost localhost.localdomain localhost4 localhost4.localdomain4
::1         localhost localhost.localdomain localhost6 localhost6.localdomain6
192.168.20.10 controller
192.168.20.133 computer
EOF
echo "--- hosts ---"; cat /etc/hosts
echo "--- nova (already on .20 plane?) ---"
grep -nE "^(my_ip|server_proxyclient_address|proxyclient_address|base_url|novncproxy_base_url)" /etc/nova/nova.conf
echo "--- reachability to controller now ---"
ping -c 2 -W 2 controller 2>&1 | tail -2
timeout 5 bash -c 'cat < /dev/null > /dev/tcp/controller/5672' && echo RABBIT_REACHABLE || echo RABBIT_STILL_BLOCKED
timeout 5 bash -c 'cat < /dev/null > /dev/tcp/controller/3306' && echo MYSQL_REACHABLE || echo MYSQL_STILL_BLOCKED
echo "ALL_DONE"
