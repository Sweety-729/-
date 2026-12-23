echo "=== libvirtd why inactive ==="
systemctl status libvirtd --no-pager -n 4 2>&1 | head -12
echo "=== virt driver in nova.conf ==="
grep -nE "^(virt_type|connection_uri|live_migration)" /etc/nova/nova.conf 2>/dev/null | head
echo "=== linuxbridge agent log errors (last) ==="
tail -n 6 /var/log/neutron/linuxbridge-agent.log 2>&1
echo "=== is ens33 slaved to a bridge here? ==="
ls -l /sys/class/net/ens33/master 2>/dev/null || echo ENS33_NOT_SLAVED
echo "=== bridges on compute ==="
ip -br link show type bridge
echo "=== cinder-volume backend ==="
grep -nE "^(enabled_backends|.*iscsi|glance_api_servers)" /etc/cinder/cinder.conf 2>/dev/null | head
