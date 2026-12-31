#!/usr/bin/env bash
# Run from ~/gem5. The original 2 GHz results are already available, so we only perform runs for 1GHz, 3GHz and 4GHz clock speeds.
set -e

results=./gem5_project/P2_Q3_benchmark_freq_res
run=0

for clock in 1GHz 4GHz 3GHz; do
    ./build/ARM/gem5.opt -d "$results/bzip2_$clock" \
        configs/deprecated/example/se.py --cpu-type=MinorCPU --caches --l2cache \
        --cpu-clock="$clock" \
        -c cpu_benchmarks/bzip2/src/bzip2_bench \
        -o "cpu_benchmarks/bzip2/data/input.mixed" -I 100000000
    run=$((run + 1))
    echo "Finished simulation #$run (bzip2, $clock)"
done

for clock in 1GHz 4GHz 3GHz; do
    ./build/ARM/gem5.opt -d "$results/gapbs_pr_$clock" \
        configs/deprecated/example/se.py --cpu-type=MinorCPU --caches --l2cache \
        --cpu-clock="$clock" \
        -c cpu_benchmarks/gapbs_pr/src/gapbs_pr \
        -o "-f cpu_benchmarks/gapbs_pr/data/graph.sg -n 2" -I 100000000
    run=$((run + 1))
    echo "Finished simulation #$run (gapbs_pr, $clock)"
done

echo "ALL 6 RUNS FINISHED"