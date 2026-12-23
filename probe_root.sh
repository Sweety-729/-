echo "=== keystone status ==="
systemctl status openstack-keystone --no-pager -n 8 2>&1 | head -16
echo "=== mysql users host pattern ==="
mysql -N -e "select concat(user,'@',host) from mysql.user where user in ('nova','neutron','glance','cinder','keystone','placement') group by user,host;" 2>&1 | sort -u
echo "=== transport_url / database sample ==="
grep -hE "^(transport_url|connection)" /etc/nova/nova.conf /etc/neutron/neutron.conf /etc/glance/glance-api.conf /etc/cinder/cinder.conf 2>/dev/null | sort -u
echo "=== is .45.10 still needed anywhere? (config grep) ==="
grep -rl "192\.168\.45\." /etc/nova /etc/neutron /etc/glance /etc/cinder /etc/keystone /etc/placement /etc/openstack-dashboard /etc/my.cnf.d /etc/hosts 2>/dev/null
echo "=== compute reachable at .45 plane? ==="
ping -c 1 -W 2 192.168.45.13 2>&1 | tail -1
