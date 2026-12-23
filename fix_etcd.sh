set -e
cp -a /etc/etcd/etcd.conf /root/migbak/etcd.conf.bak 2>/dev/null || true
sed -i 's|192\.168\.45\.10|192.168.20.10|g' /etc/etcd/etcd.conf
echo "=== after ==="
grep -nE "192\.168\." /etc/etcd/etcd.conf
systemctl restart etcd
sleep 5
systemctl is-active etcd
ss -lntp | grep -E ':(2379|2380)'
etcdctl --endpoints=http://192.168.20.10:2379 endpoint health 2>&1 | tail -2
