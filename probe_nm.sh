set -e
echo "=== current ifcfg-ens33 ==="
grep -H . /etc/sysconfig/network-scripts/ifcfg-ens33
echo "=== NM profile detail for ens33 ==="
nmcli -f ipv4.method,ipv4.addresses,ipv4.gateway,ipv4.dns,connection.master,connection.slave-type connection show ens33
echo "=== is there an NM connection that enslaves ens33 to the bridge? ==="
nmcli -f NAME,TYPE,connection.master,connection.slave-type connection show | grep -iE 'bridge|slave' || echo "NO_NM_SLAVE_PROFILE"
echo "=== where does brq profile come from ==="
ls -l /etc/sysconfig/network-scripts/ifcfg-brq* 2>/dev/null || echo NO_IFCFG_BRIDGE
nmcli -f name,type,connection.interface-name,bridge.port-slave connection show brq1d95064e-26 2>&1 | head -8
