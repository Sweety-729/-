echo "=== services on controller ==="
for s in mariadb rabbitmq-server memcached openstack-keystone openstack-glance-api openstack-nova-api neutron-server httpd; do printf "%-28s %s\n" "$s" "$(systemctl is-active $s 2>&1)"; done
echo "=== listen ports ==="
ss -lntp | grep -E ':(3306|5672|5000|9292|8774|9696|80)\b' | awk '{print $4}' | sort -u
echo "=== mysql bind-address ==="
grep -rn "bind-address" /etc/my.cnf.d/ 2>/dev/null
echo "=== can controller reach compute .20.133 ? ==="
ping -c 2 -W 2 192.168.20.133 2>&1 | tail -2
echo "=== keystone endpoint sample ==="
timeout 20 bash -c 'source /root/admin-login 2>/dev/null; openstack endpoint list -f csv 2>&1 | head -5'
echo "=== admin-login exists? ==="
ls -l /root/admin-login 2>&1
