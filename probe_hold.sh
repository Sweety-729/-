echo "=== who holds .20.10 right now ==="
ip -o addr show | grep 192.168.20.10
echo "=== ens33 slave state ==="
ls -l /sys/class/net/ens33/master 2>/dev/null || echo ENS33_NOT_SLAVED
echo "=== route for our ssh source ==="
ip route get 192.168.20.1
echo "=== is ens33 profile active on device? ==="
nmcli -f NAME,TYPE,DEVICE,STATE connection show --active
