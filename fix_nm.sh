set -e
echo "=== set ens33 profile to new static mgmt addressing ==="
nmcli connection modify ens33 \
  ipv4.method manual \
  ipv4.addresses 192.168.20.10/24 \
  ipv4.gateway 192.168.20.2 \
  ipv4.dns 192.168.20.2 \
  ipv4.dns-search "" \
  connection.autoconnect yes
nmcli -f ipv4.method,ipv4.addresses,ipv4.gateway,ipv4.dns connection show ens33
echo "STEP1_DONE_BRIDGE_STILL_PRESENT"
