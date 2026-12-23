import sys, json, os, io
import paramiko

sys.stdout = io.TextIOWrapper(sys.stdout.buffer, encoding="utf-8", errors="replace")

HOSTS = {
    "compute": "192.168.20.133",
    "controller": "192.168.20.10",
}
USER = "root"
PW = os.environ.get("OE_ROOT_PW", "")

def run(host_key, cmd, timeout=120):
    host = HOSTS.get(host_key)
    if not host:
        return {"error": f"host {host_key} not reachable"}
    c = paramiko.SSHClient()
    c.set_missing_host_key_policy(paramiko.AutoAddPolicy())
    try:
        c.connect(host, username=USER, password=PW, timeout=20,
                  banner_timeout=30, auth_timeout=30,
                  look_for_keys=False, allow_agent=False)
    except Exception as e:
        return {"error": "connect failed: %r" % (e,)}
    try:
        _, out, err = c.exec_command(cmd, timeout=timeout, get_pty=False)
        o = out.read().decode("utf-8", "replace")
        e = err.read().decode("utf-8", "replace")
        rc = out.channel.recv_exit_status()
        return {"rc": rc, "stdout": o, "stderr": e}
    finally:
        c.close()

if __name__ == "__main__":
    host_key = sys.argv[1]
    arg = sys.argv[2]
    # If arg points to an existing local file, use its contents as the script.
    if os.path.isfile(arg):
        with open(arg, "r", encoding="utf-8-sig") as f:
            cmd = f.read()
    else:
        cmd = arg
    print(json.dumps(run(host_key, cmd), ensure_ascii=False))
