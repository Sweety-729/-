timeout 5 bash -c "cat < /dev/null > /dev/tcp/controller/3306" && echo MYSQL_REACHABLE || echo MYSQL_BLOCKED
timeout 5 bash -c "cat < /dev/null > /dev/tcp/controller/5672" && echo RABBIT_REACHABLE || echo RABBIT_BLOCKED
systemctl start libvirtd; sleep 2; systemctl is-active libvirtd
systemctl restart neutron-linuxbridge-agent; sleep 1; systemctl is-active neutron-linuxbridge-agent
systemctl restart openstack-nova-compute; sleep 1; systemctl is-active openstack-nova-compute
systemctl restart openstack-cinder-volume; sleep 1; systemctl is-active openstack-cinder-volume
systemctl restart httpd; sleep 1; systemctl is-active httpd
echo RESTART_DONE
