echo "=== any file still referencing old root pw? ==="
grep -rl "123456@qq.com" /etc /root 2>/dev/null | head -10 || echo NONE
echo "=== ssh keys between nodes (unaffected by passwd change) ==="
ls -l /root/.ssh/ 2>/dev/null | head -6
echo "=== password policy note ==="
grep -nE "^(minlen|ucredit|lcredit|dcredit|ocredit)" /etc/security/pwquality.conf 2>/dev/null | head -6 || echo "pwquality defaults"
