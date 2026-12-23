echo "=== current sshd auth settings ==="
grep -nE "^(PasswordAuthentication|PermitRootLogin)" /etc/ssh/sshd_config 2>/dev/null || echo "defaults (both allowed)"
echo "=== set new root password ==="
printf '%s\n%s\n' 'yansi729' 'yansi729' | passwd root 2>&1 | tail -3
echo "RC=$?"
