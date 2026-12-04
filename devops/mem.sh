#!/bin/bash
set -e
docker system prune -a -f
yum clean all 2>/dev/null || true
rm -rf /var/cache/yum
yum autoremove -y 2>/dev/null || true
journalctl --vacuum-time=1s 2>/dev/null || true
rm -rf /root/.bash_history /root/.docker
sync && echo 3 | tee /proc/sys/vm/drop_caches >/dev/null 2>&1 || true
df -h
free -h