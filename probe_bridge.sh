set -e
echo "=== controller: current bridge/tap state ==="
ip -br addr; echo "---"; bridge link show; echo "---"
ls -l /sys/class/net/ens33/master 2>/dev/null || echo ENS33_NOT_SLAVED
echo "=== NM connections ==="
nmcli -f NAME,TYPE,DEVICE connection show
echo "=== does a stale ens33->bridge slave profile exist? ==="
grep -H . /etc/sysconfig/network-scripts/ifcfg-* 2>/dev/null | grep -iE 'bridge|slave|master' || echo NO_SLAVE_IFCFG
echo "=== neutron linuxbridge provider mapping ==="
grep -n physical_interface_mappings /etc/neutron/plugins/ml2/linuxbridge_agent.ini
echo "=== ml2 ini full net section ==="
grep -nE "^(physical_network|tenant|type_drivers|mechanism)" /etc/neutron/plugins/ml2/ml2_conf.ini
echo "=== router + floating ports (source of tap) ==="
source /root/admin-login 2>/dev/null
openstack network agent list -f value -c Host
openstack port list -f csv 2>&1 | head -12
