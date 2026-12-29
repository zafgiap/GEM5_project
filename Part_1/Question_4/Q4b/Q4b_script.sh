#!/usr/bin/env bash
# Part 1, Q4.b. Run from the gem5 root directory.
set -e

read -r -p "Enter your AEM: " AEM
if [[ ! $AEM =~ ^[0-9]+$ ]]; then
    echo "AEM must contain only digits." >&2
    exit 1
fi

N=$((10000 + 37 * (10#$AEM % 1000)))
echo "N = $N"

# Use the same executable, CPU frequency and cache sizes in both runs.
BINARY="$PWD/gem5_project/Q3a/gem5_sum"
CPU_FREQ=2GHz
L1I=32KiB
L1D=32KiB
L2=2MiB

# my_se.py fixes the board clock at 1 GHz and uses 512 MiB of DDR3-1600.
echo "Running my_se.py..."
./build/ARM/gem5.opt -d ./gem5_project/Q4b/results_my_script \
    ./gem5_project/Q4a/my_se.py \
    --cpu-freq "$CPU_FREQ" \
    --l1i-size "$L1I" --l1d-size "$L1D" --l2-size "$L2" \
    "$BINARY" "$N"

echo "Running se.py..."
./build/ARM/gem5.opt -d ./gem5_project/Q4b/results_se_script \
    ./configs/deprecated/example/se.py \
    --cpu-type=MinorCPU --num-cpus=1 \
    --cpu-clock="$CPU_FREQ" --sys-clock=1GHz \
    --caches --l2cache \
    --l1i_size="$L1I" --l1d_size="$L1D" --l2_size="$L2" \
    --mem-type=DDR3_1600_8x8 --mem-channels=1 --mem-size=512MiB \
    -c "$BINARY" -o "$N"

echo "Both runs finished."
