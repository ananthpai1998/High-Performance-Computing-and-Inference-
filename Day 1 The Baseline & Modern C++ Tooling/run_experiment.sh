#!/bin/bash

# Ensure script is run as root
if [ "$EUID" -ne 0 ]; then
  echo "Please run as root (sudo ./run_experiment.sh)"
  exit
fi

# Dependency check for cset
if ! command -v cset &> /dev/null; then
    echo "[ERROR] 'cset' is not installed."
    echo "Please install it by running: sudo apt install cpuset"
    exit 1
fi

# ==========================================
# CONFIGURATION
# ==========================================
CORE=1 

EVENTS="cycles,instructions,task-clock,bus-cycles"
EVENTS="$EVENTS,stalled-cycles-frontend,stalled-cycles-backend"
EVENTS="$EVENTS,L1-dcache-loads,L1-dcache-load-misses"
EVENTS="$EVENTS,L1-icache-loads,L1-icache-load-misses"
EVENTS="$EVENTS,l2_rqsts.miss,l2_rqsts.references"
EVENTS="$EVENTS,LLC-loads,LLC-load-misses"
EVENTS="$EVENTS,dTLB-loads,dTLB-load-misses"
EVENTS="$EVENTS,iTLB-loads,iTLB-load-misses"
EVENTS="$EVENTS,page-faults,context-switches"

# ==========================================
# PRE-FLIGHT OPTIMIZATIONS
# ==========================================
echo "[SYSTEM] Locking CPU frequency to maximum..."
cpupower frequency-set -g performance > /dev/null 2>&1

# Check if irqbalance exists before trying to stop it
if systemctl list-unit-files | grep -q irqbalance.service; then
    echo "[SYSTEM] Stopping irqbalance (preventing hardware interrupts)..."
    systemctl stop irqbalance
    HAS_IRQBALANCE=1
else
    echo "[SYSTEM] irqbalance service not found (skipping stop command)."
    HAS_IRQBALANCE=0
fi

echo "[SYSTEM] Setting up cset shield on Core $CORE..."
cset shield --reset > /dev/null 2>&1
cset shield --cpu $CORE -k on

# ==========================================
# COMPILATION & SETUP
# ==========================================
echo "[SETUP] Compiling C++ with -O0 (No Optimization)..."
g++ -O0 getMatrix.cpp -o getMatrix_cpp
g++ -O0 mat_mul.cpp -o mat_mul_cpp

echo "[SETUP] Generating Data..."
./getMatrix_cpp
python3 getMatrix.py

# ==========================================
# BENCHMARK EXECUTION
# ==========================================

echo ""
echo "####################################################"
echo "  RUNNING C++ BENCHMARK (Shielded on Core $CORE)"
echo "####################################################"
echo 3 > /proc/sys/vm/drop_caches
cset shield --exec -- perf stat -e $EVENTS -r 3 ./mat_mul_cpp

echo ""
echo "####################################################"
echo "  RUNNING PYTHON BENCHMARK (Shielded on Core $CORE)"
echo "####################################################"
echo 3 > /proc/sys/vm/drop_caches
cset shield --exec -- perf stat -e $EVENTS -r 3 python3 mat_mul.py

# ==========================================
# TEARDOWN & CLEANUP
# ==========================================
echo ""
echo "[CLEANUP] Tearing down cset shield..."
cset shield --reset > /dev/null 2>&1

if [ "$HAS_IRQBALANCE" -eq 1 ]; then
    echo "[CLEANUP] Restarting irqbalance..."
    systemctl start irqbalance
fi

echo "[CLEANUP] Restoring CPU frequency governor to powersave..."
cpupower frequency-set -g powersave > /dev/null 2>&1

echo "Done."