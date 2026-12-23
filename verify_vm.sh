source /root/admin-login 2>/dev/null
echo "=== addresses ==="
openstack server show selftest-vm -f value -c addresses 2>&1
echo "=== hypervisor ==="
openstack server show selftest-vm -f value -c OS-EXT-SRV-ATTR:host 2>&1
echo "=== VNC console url ==="
openstack console url show selftest-vm 2>&1 | head -6
echo "=== serial console url ==="
openstack console url show --serial selftest-vm 2>&1 | head -4
echo "=== console log (cirros boot) ==="
openstack console log show selftest-vm 2>&1 | tail -8
echo "=== ping instance from controller ==="
IP=$(openstack server show selftest-vm -f value -c addresses | grep -oE "192\.168\.[0-9.]+" | head -1)
echo "instance IP = $IP"
ping -c 3 -W 2 "$IP" 2>&1 | tail -2
