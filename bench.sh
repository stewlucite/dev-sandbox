#!/bin/bash
{
echo "===CPU==="; lscpu | grep -E 'Model name|^CPU\(s\)|Thread|Core per|MHz|Architecture'
echo "===MEM==="; free -h
echo "===DISK==="; df -h / /workspaces
echo "===OS==="; uname -a; head -2 /etc/os-release
echo "===TOOLS==="; java -version 2>&1 | head -1; node -v; python3 -V; gcc --version | head -1
echo "===BENCH single-core python sum 20M==="
time python3 -c "print(sum(i*i for i in range(20000000)))"
echo "===BENCH 4-core parallel==="
time seq 1 4 | xargs -P4 -I{} python3 -c "print(sum(i*i for i in range(20000000)))"
echo "===DISK IO 1GB write==="
time dd if=/dev/zero of=/tmp/testfile bs=1M count=1024 conv=fdatasync 2>&1 | tail -1; rm /tmp/testfile
echo "===NET download 50MB==="
curl -s -o /dev/null -w '%{speed_download} B/s\n' https://speed.cloudflare.com/__down?bytes=50000000
} > bench-result.txt 2>&1
git config user.email "dev-sandbox@stewlucite"
git config user.name "dev-sandbox"
git add bench-result.txt && git commit -m "bench result" && git push origin HEAD:bench-result --force
