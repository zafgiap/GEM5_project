#!/usr/bin/env bash
# Run from the gem5 root directory: ~/gem5.
set -e

./build/ARM/gem5.opt -d ./gem5_project/P2_benchmark_res/bzip2 \
    configs/deprecated/example/se.py --cpu-type=MinorCPU --caches --l2cache \
    -c cpu_benchmarks/bzip2/src/bzip2_bench \
    -o "cpu_benchmarks/bzip2/data/input.mixed" -I 100000000
echo "Finished simulation #1"

./build/ARM/gem5.opt -d ./gem5_project/P2_benchmark_res/gapbs_pr \
    configs/deprecated/example/se.py --cpu-type=MinorCPU --caches --l2cache \
    -c cpu_benchmarks/gapbs_pr/src/gapbs_pr \
    -o "-f cpu_benchmarks/gapbs_pr/data/graph.sg -n 2" -I 100000000
echo "Finished simulation #2"

./build/ARM/gem5.opt -d ./gem5_project/P2_benchmark_res/sha \
    configs/deprecated/example/se.py --cpu-type=MinorCPU --caches --l2cache \
    -c cpu_benchmarks/sha/src/sha \
    -o "cpu_benchmarks/sha/data/input_large.asc cpu_benchmarks/sha/data/input_large.asc" -I 100000000
echo "Finished simulation #3"

./build/ARM/gem5.opt -d ./gem5_project/P2_benchmark_res/qsort \
    configs/deprecated/example/se.py --cpu-type=MinorCPU --caches --l2cache \
    -c cpu_benchmarks/qsort/src/qsort_large \
    -o "cpu_benchmarks/qsort/data/input_large.dat" -I 100000000
echo "Finished simulation #4"

./build/ARM/gem5.opt -d ./gem5_project/P2_benchmark_res/jacobi2d \
    configs/deprecated/example/se.py --cpu-type=MinorCPU --caches --l2cache \
    -c cpu_benchmarks/jacobi2d/src/jacobi2d -I 100000000
echo "Finished simulation #5"

echo "FINISHED ALL 5 RUNS"