#!/bin/bash
echo "===== SYSTEM INFORMATION ====="
echo "Hostname: $(hostname)"
echo "Kernel: $(uname -r)"
. /etc/os-release
echo "OS: $PRETTY_NAME"
echo "Uptime: $(uptime -p 2>/dev/null || uptime)"
echo "User: $(whoami)"
echo "CPU cores: $(nproc)"
