
#!/bin/bash

# ==========================================
# CPU MONITORING SCRIPT
# Module 02 - System Monitoring
# ==========================================

echo "======================================"
echo "          CPU MONITORING"
echo "======================================"

echo ""
echo "CPU INFORMATION:"
echo "----------------"
echo "CPU Cores: $(nproc)"
echo "CPU Model: $(lscpu | grep 'Model name' | cut -d ':' -f 2 | xargs)"

echo ""
echo "CPU LOAD AVERAGE:"
echo "-----------------"
uptime | awk -F'load average:' '{print $2}'

echo ""
echo "CPU UTILIZATION:"
echo "----------------"
top -bn2 | grep "%Cpu(s)" | tail -1

echo ""
echo "TOP 10 CPU-CONSUMING PROCESSES:"
echo "-------------------------------"
ps -eo pid,ppid,comm,%cpu,%mem --sort=-%cpu | head -11

echo ""
echo "======================================"
echo "       CPU MONITORING COMPLETE"
echo "======================================"

