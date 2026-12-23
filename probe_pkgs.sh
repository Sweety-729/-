echo "=== rpm check ==="
for p in openstack-nova-compute openstack-neutron-linuxbridge openstack-neutron-common openstack-cinder openstack-selinux; do printf "%s=" "$p"; rpm -q "$p" 2>&1 | head -1; done
echo "=== unit files present? ==="
ls /usr/lib/systemd/system/ 2>/dev/null | grep -ciE 'openstack|neutron|nova'
systemctl list-unit-files 2>/dev/null | grep -iE 'openstack|neutron|nova' | head -20
echo "=== config file existence ==="
for f in /etc/nova/nova.conf /etc/neutron/plugins/ml2/linuxbridge_agent.ini /etc/nova/nova-compute.conf; do printf "%s=" "$f"; test -f "$f" && echo YES || echo NO; done
echo "=== logs dir ==="
ls /var/log/ 2>/dev/null | head -25
echo "=== hostname of this box ==="
hostname; cat /etc/openstack-release 2>/dev/null | head -3
