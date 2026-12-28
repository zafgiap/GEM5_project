#!/usr/bin/env bash
# Run from ~/gem5 with myprog_arm already compiled.
set -e

read -r -p "Enter your AEM: " AEM
if [[ ! $AEM =~ ^[0-9]+$ ]]; then
    echo "AEM must contain only digits." >&2
    exit 1
fi

N=$((10000 + 37 * (10#$AEM % 1000)))
echo "N = $N"

echo "Running MinorCPU..."
./build/ARM/gem5.opt -d sum_minor_3a configs/deprecated/example/se.py \
    --cpu-type=MinorCPU --caches -c gem5_sum -o "$N"

echo "Running TimingSimpleCPU..."
./build/ARM/gem5.opt -d sum_timing_3a configs/deprecated/example/se.py \
    --cpu-type=TimingSimpleCPU --caches -c gem5_sum -o "$N"