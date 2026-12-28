#!/usr/bin/env bash
# Run from ~/gem5. Reuse the compiled Q3a binary (dependency) and the two Q3a baseline runs (no dependency).
set -euo pipefail

gem5=./build/ARM/gem5.opt
config=configs/deprecated/example/se.py
if [[ ! -x $gem5 || ! -f $config ]]; then
    echo "Run this script from the gem5 root directory (usually ~/gem5)." >&2
    exit 1
fi

# Use the project containing this script, or detect the existing project.
case "$(realpath "$0")" in
    "$PWD/gem5-project/"*) project=./gem5-project ;;
    "$PWD/gem5_project/"*) project=./gem5_project ;;
    *)
        project=./gem5-project
        if [[ ! -d $project && -d ./gem5_project ]]; then
            project=./gem5_project
        fi
        ;;
esac
out="$project/Q3c"
binary="$project/Q3a/gem5_sum"
for candidate in "$binary" "$out/gem5_sum" ./gem5_sum; do
    if [[ -f $candidate ]]; then
        binary=$candidate
        break
    fi
done
if [[ ! -f $binary ]]; then
    echo "Cannot find gem5_sum in $project/Q3a, $out or the gem5 root." >&2
    exit 1
fi

read -r -p "Enter your AEM: " AEM
if [[ ! $AEM =~ ^[0-9]+$ ]]; then
    echo "AEM must contain only digits." >&2
    exit 1
fi
N=$((10000 + 37 * (10#$AEM % 1000)))
echo "N = $N"
echo "Binary: $binary"
echo "Results: $out"

run_pair() {
    local label=$1 cpu dir
    shift
    for cpu in MinorCPU TimingSimpleCPU; do
        dir="$out/${label}_${cpu}"
        mkdir -p "$dir"
        echo "Running $cpu with $* -> $dir"
        "$gem5" -d "$dir" "$config" --cpu-type="$cpu" --caches \
            -c "$binary" -o "$N" "$@"
    done
}

# 1. Change only the CPU clock. Keep the default memory model.
run_pair freq_1GHz --cpu-clock=1GHz
run_pair freq_3GHz --cpu-clock=3GHz

# 2. Change only the memory model. Each new process uses the default 2 GHz.
run_pair mem_DDR3_2133_8x8 --mem-type=DDR3_2133_8x8
run_pair mem_DDR4_2400_8x8 --mem-type=DDR4_2400_8x8

echo "All eight simulations completed. Results are in $out."
