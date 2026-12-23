echo "=== hosts ==="
cat /etc/hosts
echo "=== ping controller ==="
ping -c 2 -W 2 controller
echo "=== ssh to controller (key?) ==="
timeout 12 ssh -o BatchMode=yes -o StrictHostKeyChecking=no -o ConnectTimeout=8 root@192.168.45.10 'hostname; ip -br addr' 2>&1 | head -8
