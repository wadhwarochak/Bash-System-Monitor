
#!/bin/bash

# ==========================================
# SYSTEM INFORMATION MONITORING SCRIPT
# Module 02 - System Monitoring
# ==========================================

echo "======================================"
echo "        SYSTEM INFORMATION"
echo "======================================"

echo ""
echo "Hostname:"
hostname

echo ""
echo "Kernel Version:"
uname -r

echo ""
echo "Operating System:"
grep '^PRETTY_NAME=' /etc/os-release | cut -d '"' -f 2

echo ""
echo "System Uptime:"
uptime

echo ""
echo "Logged-in User:"
whoami

echo ""
echo "======================================"
echo "       INFORMATION COMPLETE"
echo "======================================"

