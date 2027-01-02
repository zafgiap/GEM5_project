#!/usr/bin/env bash
# Run from ~/gem5. Usage: bash gem5_project/P2_S2.sh [both|jacobi2d|gapbs_pr] [--dry-run]
# Rerun to resume. Use a fresh output root if the binaries or inputs change.

set -euo pipefail
export LC_ALL=C
root=./gem5_project/P2_S2_benchmark_mem_res
gem5=./build/ARM/gem5.opt
se=configs/deprecated/example/se.py
dry=0
if [[ ${!#} == --dry-run ]]; then dry=1; set -- "${@:1:$#-1}"; fi
case ${1:-both} in
  both) benchmarks=(jacobi2d gapbs_pr);;
  jacobi2d|gapbs_pr) benchmarks=("$1");;
  *) echo "Expected both, jacobi2d or gapbs_pr" >&2; exit 2;;
esac
# Order: I size (KiB), I ways, D size (KiB), D ways, L2 size (KiB), L2 ways, line (B)
ref=(64 4 64 4 2048 8 64)
names=(l1i_size l1i_assoc l1d_size l1d_assoc l2_size l2_assoc cacheline_size)
# Two alternatives per factor, plus the reference level above.
alternatives=("32 128" "1 8" "32 128" "1 8" "512 4096" "2 16" "32 128")

# Save the required metrics at runtime
metrics() {
    awk '
      $1=="system.cpu.cpi" {c=$2}
      $1=="simInsts" {n=$2}
      $1=="system.cpu.icache.overallMissRate::total" {i=$2}
      $1=="system.cpu.dcache.overallMissRate::total" {d=$2}
      $1=="system.l2.overallMissRate::total" {l=$2}
      END {
        if (c !~ /^[0-9]+([.][0-9]+)?$/ || c+0<=0 || n<100000000 || n>100000010) exit 1
        print c "," n "," (i==""?"NA":i) "," (d==""?"NA":d) "," (l==""?"NA":l)
      }' "$1"
}

run_config() {
    local label=$1 i=$2 a=$3 d=$4 b=$5 l=$6 w=$7 line=$8
    (( i+d <= 256 && l <= 4096 )) || { echo "Cache limit exceeded" >&2; exit 1; }
    local id="I${i}k-${a}w_D${d}k-${b}w_L2${l}k-${w}w_B${line}"
    local out="$base/$id" values
    if [[ -n ${seen[$id]:-} ]]; then
        echo "$label already tested as ${seen[$id]}"
        return
    fi
    seen[$id]=$label
    echo "$bench $label $id"
    local cmd=("$gem5" -d "$out" "$se" --cpu-type=MinorCPU --cpu-clock=2GHz --caches --l2cache
        --l1i_size="${i}kB" --l1i_assoc="$a" --l1d_size="${d}kB" --l1d_assoc="$b"
        --l2_size="${l}kB" --l2_assoc="$w" --cacheline_size="$line"
        -c "$binary" "${args[@]}" -I 100000000)
    if (( dry )); then printf '%q ' "${cmd[@]}"; echo; return; fi
    mkdir -p "$out"
    if [[ -f $out/.complete && -s $out/stats.txt ]] && values=$(metrics "$out/stats.txt"); then
        echo "Reusing completed run"
    else
        rm -f "$out/.complete" "$out/stats.txt"
        if ! "${cmd[@]}" >"$out/run.log" 2>&1 || ! values=$(metrics "$out/stats.txt"); then
            echo "Failed or unexpected instruction count. Check $out/run.log and stats.txt" >&2
            exit 1
        fi
        touch "$out/.complete"
    fi
    cpi=${values%%,*}
    rows+=("$label,$i,$a,$d,$b,$l,$w,$line,$values,$id")
    echo "CPI = $cpi"
}

for bench in "${benchmarks[@]}"; do
    base="$root/$bench"
    binary="cpu_benchmarks/$bench/src/$bench"
    args=()
    if [[ $bench == gapbs_pr ]]; then args=(-o "-f cpu_benchmarks/gapbs_pr/data/graph.sg -n 2"); fi
    declare -A seen=()
    rows=()
    if (( !dry )); then
        [[ -x $gem5 && -f $se && -f $binary ]] || { echo "Check gem5 root directory and $binary" >&2; exit 1; }
        mkdir -p "$base"
        header='test,L1I_KiB,L1I_ways,L1D_KiB,L1D_ways,L2_KiB,L2_ways,line_B,CPI,simInsts,L1I_miss_rate,L1D_miss_rate,L2_miss_rate,folder'
    fi
    run_config reference "${ref[@]}"
    reference_cpi=${cpi:-0}
    best=("${ref[@]}")
    for j in "${!ref[@]}"; do
        lowest=$reference_cpi
        for v in ${alternatives[j]}; do
            cfg=("${ref[@]}")
            cfg[j]=$v
            run_config "${names[j]}_$v" "${cfg[@]}"
            if (( !dry )) && awk -v x="$cpi" -v y="$lowest" 'BEGIN {exit !(x<y)}'; then
                # best[] array contains every parameter's optimal/best value that gave the lowest CPI
                # The last 20th simulation run uses these runtime stored best values
                best[j]=$v
                lowest=$cpi
            fi
        done
    done
    run_config pdf_example 64 1 32 1 512 2 64
    for line in 32 64 128; do
        run_config "large_$line" 128 8 128 8 4096 16 "$line"
    done
    if (( dry )); then echo "One additional combination depends on measured CPIs."; continue; fi
    run_config combined "${best[@]}"
    { echo "$header"; printf '%s\n' "${rows[@]}" | sort -t, -k9,9g; } > "$base/ranked.csv"
    echo "Lowest measured CPI for $bench"
    head -n 2 "$base/ranked.csv"
done
