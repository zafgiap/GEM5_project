#!/usr/bin/env bash
# Run from ~/gem5 with gem5_sum already compiled.
set -e

read -r -p "Enter your AEM: " AEM
if [[ ! $AEM =~ ^[0-9]+$ ]]; then
    echo "AEM must contain only digits." >&2
    exit 1
fi

N=$((10000 + 37 * (10#$AEM % 1000)))
echo "N = $N"

echo "Running MinorCPU..."
./build/ARM/gem5.opt -d ./gem5_project/Q3a/results_sum_minor configs/deprecated/example/se.py \
    --cpu-type=MinorCPU --caches -c gem5_sum -o "$N"

echo "Running TimingSimpleCPU..."
./build/ARM/gem5.opt -d ./gem5_project/Q3a/results_sum_timing configs/deprecated/example/se.py \
    --cpu-type=TimingSimpleCPU --caches -c gem5_sum -o "$N"