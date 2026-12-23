set -e
TS=$(date +%Y%m%d-%H%M%S)
BK=/root/migbak-$TS
mkdir -p "$BK"
cp -a /etc/hosts /etc/nova/nova.conf /etc/neutron/metadata_agent.ini /etc/my.cnf.d/openstack.cnf /etc/sysconfig/network-scripts "$BK"/
echo "BACKUP_OK -> $BK"; ls "$BK"

# 1) /etc/hosts : controller to new reachable plane, add computer
cat > /etc/hosts <<'EOF'
127.0.0.1   localhost localhost.localdomain localhost4 localhost4.localdomain4
::1         localhost localhost.localdomain localhost6 localhost6.localdomain6
192.168.20.10 controller
192.168.20.133 computer
EOF
echo "--- hosts ---"; cat /etc/hosts

# 2) nova.conf : my_ip + proxyclient -> .20.10 ; base_url/novncproxy -> hostname
sed -i 's|^my_ip = 192\.168\.45\.10$|my_ip = 192.168.20.10|' /etc/nova/nova.conf
sed -i 's|^server_proxyclient_address = 192\.168\.45\.10$|server_proxyclient_address = 192.168.20.10|' /etc/nova/nova.conf
sed -i 's|^base_url = ws://192\.168\.45\.10:6083/$|base_url = ws://controller:6083/|' /etc/nova/nova.conf
sed -i 's|^novncproxy_base_url = http://192\.168\.45\.10:6080/vnc_auto.html$|novncproxy_base_url = http://controller:6080/vnc_auto.html|' /etc/nova/nova.conf
echo "--- nova changed ---"
grep -nE "^(my_ip|server_proxyclient_address|base_url|novncproxy_base_url)" /etc/nova/nova.conf

# 3) metadata agent -> hostname
sed -i 's|^nova_metadata_host = 192\.168\.45\.10$|nova_metadata_host = controller|' /etc/neutron/metadata_agent.ini
echo "--- metadata ---"; grep -n nova_metadata_host /etc/neutron/metadata_agent.ini

# 4) MySQL bind-address -> new IP (keep explicit; users are @'%')
sed -i 's|^bind-address=192\.168\.45\.10$|bind-address=192.168.20.10|' /etc/my.cnf.d/openstack.cnf
echo "--- mysql ---"; grep -n bind-address /etc/my.cnf.d/openstack.cnf

# 5) persist ens33 static mgmt config (was 192.168.45.10 with no BRIDGE line)
sed -i 's|^IPADDR=192\.168\.45\.10$|IPADDR=192.168.20.10|' /etc/sysconfig/network-scripts/ifcfg-ens33
IF=/etc/sysconfig/network-scripts/ifcfg-ens33
grep -q '^TYPE=' "$IF" || echo 'TYPE=Ethernet' >> "$IF"
sed -i 's|^GATEWAY=192\.168\.45\.2$|GATEWAY=192.168.20.2|' "$IF"
if grep -q '^DNS1=' "$IF"; then sed -i 's|^DNS1=.*|DNS1=192.168.20.2|' "$IF"; else echo 'DNS1=192.168.20.2' >> "$IF"; fi
grep -q '^PREFIX=' "$IF" || echo 'PREFIX=24' >> "$IF"
# drop the stale external DNS2 so resolv.conf is clean on this NAT-only segment
sed -i '/^DNS2=/d' "$IF"
echo "--- ifcfg-ens33 ---"; grep -E '^(BOOTPROTO|IPADDR|PREFIX|GATEWAY|DNS1|ONBOOT|DEVICE|NAME)=' /etc/sysconfig/network-scripts/ifcfg-ens33
echo "ALL_DONE"
