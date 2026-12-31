#!/usr/bin/env bash
# Run from the gem5 root directory: ~/gem5.
set -e

./build/ARM/gem5.opt -d ./gem5_project/P2_Q4_mybenchmark_res/mybenchmark_bzip2 \
    configs/deprecated/example/se.py --cpu-type=MinorCPU --caches --l2cache \
    --mem-type=DDR3_2133_8x8 -c cpu_benchmarks/bzip2/src/bzip2_bench \
    -o "cpu_benchmarks/bzip2/data/input.mixed" -I 100000000
echo "Finished simulation"