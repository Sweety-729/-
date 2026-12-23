echo "=== remaining .45 refs on compute ==="
grep -rn "192\.168\.45\." /etc/nova /etc/neutron /etc/cinder 2>/dev/null | grep -v '\.bak'
echo "=== fix serial base_url -> hostname ==="
sed -i 's|^base_url = ws://192\.168\.45\.10:6083/$|base_url = ws://controller:6083/|' /etc/nova/nova.conf
grep -nE "^(base_url|proxyclient_address)" /etc/nova/nova.conf
echo "=== restart mariadb on CONTROLLER happens separately; here check cinder conf ==="
grep -nE "^(auth_strategy|my_ip)" /etc/nova/nova.conf | head
