echo "=== arp/neigh on compute ==="
ip neigh show | head -20
echo "=== scan .20.x for ssh ==="
for i in 1 2 3 4 5 6 7 8 9 10 11 12 13; do
  (timeout 1 bash -c "cat < /dev/null > /dev/tcp/192.168.20.$i/22" 2>/dev/null && echo "SSH_OPEN 192.168.20.$i") &
done
wait
echo "=== done scan ==="
