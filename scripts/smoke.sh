#!/usr/bin/env bash
# Smoke test bloody: headless frame + PTY interattivo (avvio, i, digitazione, :w, :q)
set -euo pipefail
cd "$(dirname "$0")/.."

echo "== check + test =="
blood check bloody
blood test

echo "== build =="
blood build -o ./bloody

echo "== frame headless 80x24 =="
state_dir="${XDG_STATE_HOME:-/tmp/bloody-state}/blood"
mkdir -p "$state_dir"
printf '%s\n' "$PWD/README.md" > "$state_dir/mru"
XDG_STATE_HOME="${XDG_STATE_HOME:-/tmp/bloody-state}" ./bloody --frame 80 24 > /tmp/bloody-frame.txt
head -12 /tmp/bloody-frame.txt
grep -q "Recent" /tmp/bloody-frame.txt
grep -q "Find File" /tmp/bloody-frame.txt

echo "== PTY smoke: apri file, i, scrivi, :w, :q =="
tmp="$(mktemp -d)"
printf 'alpha\n' > "$tmp/file.txt"
python3 - "$PWD/bloody" "$tmp/file.txt" "$tmp/state" <<'PY'
import os, pty, time, select, fcntl, termios, struct, sys
binp, path, state = sys.argv[1:4]
pid, fd = pty.fork()
if pid == 0:
    os.environ['TERM'] = 'xterm-256color'
    os.environ['XDG_STATE_HOME'] = state
    os.execv(binp, [binp, path])
fcntl.ioctl(fd, termios.TIOCSWINSZ, struct.pack('HHHH', 24, 80, 0, 0))
os.kill(pid, 28)
def pump(t):
    end = time.time() + t
    while time.time() < end:
        r, _, _ = select.select([fd], [], [], 0.1)
        if r:
            try:
                if not os.read(fd, 65536): return
            except OSError: return
pump(1.0)
for s in [b'i', b'beta ', b'\r', b'gamma', b'\x1b', b':w\r', b':q\r']:
    os.write(fd, s); pump(0.3)
try: os.waitpid(pid, 0)
except ChildProcessError: pass
body = open(path).read()
assert 'beta' in body and 'gamma' in body, body
print('file salvato:', repr(body))
PY
echo "SMOKE OK"
