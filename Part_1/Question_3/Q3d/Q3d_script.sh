#!/usr/bin/env bash
# Run from ~/gem5/gem5_project/Q3d with bash Q3d_script.sh [path/to/sum.c]
set -euo pipefail

read -r -p "Enter your AEM: " AEM
if [[ ! $AEM =~ ^[0-9]+$ ]]; then
    echo "AEM must contain only digits." >&2
    exit 1
fi
N=$((10000 + 37 * (10#$AEM % 1000)))
N2=$((2*N))
N4=$((4*N))
echo "N = $N, 2N = $N2, 4N = $N4"

# Select the original summation source, without assuming its filename.
if [[ $# -eq 1 ]]; then
    src=$1
else
    shopt -s nullglob
    sources=(../Q3a/*.c)
    if [[ $# -gt 1 || ${#sources[@]} -ne 1 ]]; then
        echo "Specify your summation source, e.g. bash Q3d_script.sh ../Q3a/gem5_sum.c" >&2
        exit 1
    fi
    src=${sources[0]}
fi
hello=../../tests/test-progs/hello/src/hello.c
if [[ ! -f $src || ! -f $hello || ! -x ../../build/ARM/gem5.opt || ! -f ../../configs/deprecated/example/se.py ]]; then
    echo "Check the paths from Q3d: $src, $hello, ../../build/ARM/gem5.opt and ../../configs/deprecated/example/se.py" >&2
    exit 1
fi

echo "Compiling $src and $hello for AArch64..."
mkdir -p results/bin
aarch64-linux-gnu-gcc -static -O2 "$src" -o results/bin/sum_O2
aarch64-linux-gnu-gcc -static -O0 "$src" -o results/bin/sum_O0
aarch64-linux-gnu-gcc -static -O2 "$hello" -o results/bin/hello_O2
aarch64-linux-gnu-gcc -static -O0 "$hello" -o results/bin/hello_O0

aarch64-linux-gnu-objdump -d --disassemble=main results/bin/sum_O2 > results/main_O2.asm
aarch64-linux-gnu-objdump -d --disassemble=main results/bin/sum_O0 > results/main_O0.asm

# Keep the CPU, caches, clock and memory configuration identical across runs.

echo "Running sum_O2_N on MinorCPU..."
../../build/ARM/gem5.opt -d results/sum_O2_N ../../configs/deprecated/example/se.py \
    --cpu-type=MinorCPU --caches -c ./results/bin/sum_O2 -o "$N"

echo "Running sum_O2_2N on MinorCPU..."
../../build/ARM/gem5.opt -d results/sum_O2_2N ../../configs/deprecated/example/se.py \
    --cpu-type=MinorCPU --caches -c ./results/bin/sum_O2 -o "$N2"

echo "Running sum_O2_4N on MinorCPU..."
../../build/ARM/gem5.opt -d results/sum_O2_4N ../../configs/deprecated/example/se.py \
    --cpu-type=MinorCPU --caches -c ./results/bin/sum_O2 -o "$N4"

echo "Running hello_O2 on MinorCPU..."
../../build/ARM/gem5.opt -d results/hello_O2 ../../configs/deprecated/example/se.py \
    --cpu-type=MinorCPU --caches -c ./results/bin/hello_O2

echo "Running sum_O0_N on MinorCPU..."
../../build/ARM/gem5.opt -d results/sum_O0_N ../../configs/deprecated/example/se.py \
    --cpu-type=MinorCPU --caches -c ./results/bin/sum_O0 -o "$N"

echo "Running sum_O0_2N on MinorCPU..."
../../build/ARM/gem5.opt -d results/sum_O0_2N ../../configs/deprecated/example/se.py \
    --cpu-type=MinorCPU --caches -c ./results/bin/sum_O0 -o "$N2"

echo "Running sum_O0_4N on MinorCPU..."
../../build/ARM/gem5.opt -d results/sum_O0_4N ../../configs/deprecated/example/se.py \
    --cpu-type=MinorCPU --caches -c ./results/bin/sum_O0 -o "$N4"

echo "Running hello_O0 on MinorCPU..."
../../build/ARM/gem5.opt -d results/hello_O0 ../../configs/deprecated/example/se.py \
    --cpu-type=MinorCPU --caches -c ./results/bin/hello_O0

# Gather the statistics only after all eight simulations finish.
record() {
    awk -v run="$1" -v n="$2" '
        $1=="simInsts" {i=$2}
        $1=="system.cpu.numCycles" {cycles=$2}
        $1=="system.cpu.cpi" {cpi=$2}
        END {
            if (!i || !cycles || !cpi) {print "Missing statistics for " run > "/dev/stderr"; exit 1}
            print run "," n "," i "," cycles "," cpi
        }' "results/$1/stats.txt"
}
{
    echo "run,input,simInsts,numCycles,CPI"
    record sum_O2_N "$N"
    record sum_O2_2N "$N2"
    record sum_O2_4N "$N4"
    record hello_O2 NA
    record sum_O0_N "$N"
    record sum_O0_2N "$N2"
    record sum_O0_4N "$N4"
    record hello_O0 NA
} > results/summary.csv
cat results/summary.csv

# Least-squares fit over N, 2N and 4N for each optimization level.
awk -F, '
    NR==1 {next}
    {
        split($1,p,"_"); o=p[2]
        if (p[1]=="hello") {hello[o]=$3; next}
        x=$2; y=$3
        sx[o]+=x; sy[o]+=y; xx[o]+=x*x; xy[o]+=x*y
    }
    END {
        print "build,alpha,beta,hello_simInsts,beta_minus_hello"
        for (j=2;j>=0;j-=2) {
            o="O" j
            a=(3*xy[o]-sx[o]*sy[o])/(3*xx[o]-sx[o]^2)
            b=(sy[o]-a*sx[o])/3
            printf "%s,%.8f,%.2f,%s,%.2f\n",o,a,b,hello[o],b-hello[o]
        }
    }' results/summary.csv | tee results/fit.csv

