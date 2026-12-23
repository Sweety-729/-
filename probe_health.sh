echo "=== admin-login file ==="
ls -l /root/admin-login 2>&1
echo "=== try openstack token from compute ==="
timeout 25 bash -c 'source /root/admin-login 2>/dev/null; openstack --os-auth-url http://192.168.45.10:5000/v3 --os-username admin --os-password 000000 --os-project-name admin --os-user-domain-name default --os-project-domain-name default token issue' 2>&1 | head -12
echo "=== what listens locally ==="
ss -lntp | head -20
echo "=== nova-compute log tail ==="
tail -n 12 /var/log/nova/nova-compute.log 2>&1
