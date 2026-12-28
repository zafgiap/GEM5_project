# PART 1 - Question 3

### AtomicSimpleCPU
AtomicSimpleCPU is a simple, non-pipelined, in-order CPU model designed for fast functional simulation. It uses atomic memory accesses, meaning that memory requests are processed immediately and their latencies are estimated without explicitly simulating the intermediate timing of memory transactions. Consequently, it provides high simulation speed at the expense of timing accuracy. This model is particularly suitable for functional testing, cache warming and fast-forwarding through computationally expensive portions of a program where detailed performance analysis is unnecessary.

### TimingSimpleCPU
TimingSimpleCPU is a non-pipelined, in-order CPU model that incorporates detailed memory access timing. Unlike AtomicSimpleCPU, it sends timing requests to the memory hierarchy and stalls until the corresponding responses are received. As a result, delays introduced by cache misses, memory accesses and resource contention are reflected in the simulated execution time. However, it does not explicitly model instruction pipelining or overlapping instruction execution. This model is particularly useful for evaluating memory hierarchy performance while maintaining relatively low simulation complexity.

### MinorCPU
MinorCPU is a detailed, configurable, in-order CPU model that implements a four-stage instruction pipeline consisting of **Fetch1**, **Fetch2**, **Decode** and **Execute** states. It supports overlapping instruction processing, branch prediction, configurable functional units and instruction dependency tracking. Instruction issuing and commitment are handled within the Execute stage. Additionally, it models memory access latencies, pipeline stalls and resource limitations, allowing a more realistic representation of processor behaviour. Consequently, MinorCPU is particularly suitable for microarchitectural studies and detailed performance analysis of in-order processors, at the expense of increased simulation time.

## 3.a

> [!WARNING]
> The program was cross-compiled for **AArch64** using the `-O2` optimization level and static linking (`-static`):
>
> ```aarch64-linux-gnu-gcc -O2 -static gem5_sum.c -o gem5_sum```

To execute the same `gem5_sum.c` program under two different CPU configurations, we created a Bash script (`Q3a_script.sh`) that calculates the personalized input parameter N and sequentially executes both gem5 simulations using the appropriate CPU configuration options. Both simulations were performed with identical default configuration parameters, varying only the CPU model. 

> [!WARNING]
> This logic: Use a bash script to automate many GEM5 simulation runs, was used everywhere in this project.

- *Used script: `Question_3/Q3a/Q3a_script.sh`*
- *Results: Inside `Q3a/`*

The following table summarizes the results extracted from the corresponding `stats.txt` files.

| Statistic | MinorCPU | TimingSimpleCPU |
|---|---:|---:|
| CPU Frequency | 2 GHz | 2 GHz |
| `simSeconds` | 0.000236 | 0.000321 |
| `simTicks` | 236,344,500 | 320,781,000 |
| `simInsts` | 223,804 | 223,804 |
| `simOps` | 227,867 | 227,867 |
| `system.cpu.numCycles` | 472,689 | 641,562 |
| `system.cpu.cpi` | 2.112067 | 2.866624 |
| `system.cpu.ipc` | 0.473470 | 0.348842 |
| `hostSeconds` | 0.90 | 0.25 |
| `hostInstRate` | 247,839 | 881,739 |

## 3.b Comparison and interpretation of CPU performance results

- **CPU Frequency, `simInsts` and `simOps`:** Both CPU models operate at the same clock frequency (2 GHz) and commit an identical number of instructions (223,804) and micro-operations (227,867). This is expected since both processors implement the same ISA and execute the same binary with identical input parameters, following the same architectural execution path.
- **`simSeconds`, `simTicks` and `system.cpu.numCycles`:** MinorCPU achieves significantly lower execution time, requiring 472,689 clock cycles compared to 641,562 cycles for TimingSimpleCPU. This difference is primarily attributed to MinorCPU's four-stage pipeline, which enables overlapping instruction execution and improves instruction throughput. Conversely, TimingSimpleCPU processes instructions sequentially, stalling during memory accesses until the corresponding responses are received.
- **`system.cpu.cpi` and `system.cpu.ipc`:** MinorCPU achieves a lower CPI (2.11 versus 2.87) and a higher IPC (0.47 versus 0.35), demonstrating its ability to exploit instruction-level parallelism (ILP). Its branch prediction mechanism further contributes to pipeline utilization, achieving approximately 98.84% conditional branch prediction accuracy (670 incorrect predictions out of 57,520), which is consistent with the highly predictable nature of the summation loop. Nevertheless, data dependencies, memory access latencies and pipeline stalls can limit the achievable IPC.
- **`hostSeconds` and `hostInstRate`:** Despite its superior simulated execution performance, MinorCPU requires more host execution time (0.90 s versus 0.25 s) and achieves a lower host instruction simulation rate. This is attributed to the additional computational overhead introduced by modelling pipeline stages, functional units, instruction dependencies and branch prediction.

According to the CPU performance equation:

$$
T_{CPU}=\frac{IC\cdot CPI}{f_{CPU}}
$$

Since both the instruction count ($IC$) and clock frequency ($f_{CPU}$) remain identical, the execution time difference is directly proportional to the CPI difference. Therefore, the achieved speedup is:

$$
Speedup=\frac{T_{TimingSimpleCPU}}{T_{MinorCPU}}=\frac{CPI_{TimingSimpleCPU}}{CPI_{MinorCPU}}=\frac{2.866624}{2.112067}\approx \boxed{1.357}
$$

Consequently, MinorCPU achieves a 26.32% reduction in simulated execution time, at the expense of increased simulation complexity and host computational overhead. To put it plainly, MinorCPU executes the same program faster but requires more host simulation time due to its increased complexity.

## 3.c Impact of CPU frequency and memory technology on execution performance

- *Used script: `Question_3/Q3c/Q3c_script.sh`*
- *Results: Inside `Q3c/`*

To investigate the influence of CPU frequency and memory technology on execution performance, two separate experiments were conducted. In each experiment, only one configuration parameter was modified at a time, keeping all remaining simulation parameters identical. The measurements obtained in Question 3.a were used as the baseline configuration.

Across all ten simulations, the number of committed instructions (`simInsts = 223,804`) and micro-operations (`simOps = 227,867`) remained constant. Both CPU models executed the same AArch64 binary.

### 3.c.i CPU frequency variation

The CPU operating frequency was varied between 1 GHz, 2 GHz and 3 GHz, while maintaining the default memory configuration.

| CPU Model | Frequency | Execution time (μs) | CPU cycles | CPI | Speedup relative to 1 GHz |
|---|---:|---:|---:|---:|---:|
| MinorCPU | 1 GHz | 389.207 | 389,207 | 1.7391 | 1.000× |
| MinorCPU | 2 GHz | 236.345 | 472,689 | 2.1121 | 1.647× |
| MinorCPU | 3 GHz | 185.590 | 557,327 | 2.4902 | 2.097× |
| TimingSimpleCPU | 1 GHz | 559.495 | 559,495 | 2.4999 | 1.000× |
| TimingSimpleCPU | 2 GHz | 320.781 | 641,562 | 2.8666 | 1.744× |
| TimingSimpleCPU | 3 GHz | 242.080 | 726,966 | 3.2482 | 2.311× |

*Execution times were calculated using `simTicks` and `simFreq` to avoid the rounding limitations of `simSeconds`.*

**Observations and justification**

- **Execution time.** Increasing the CPU frequency reduces the execution time of both processor models. However, tripling the operating frequency results in a speedup of 2.097× for MinorCPU and 2.311× for TimingSimpleCPU, falling below the theoretical linear speedup of 3×.
- **CPU cycles and CPI.** Despite the reduction in execution time, both the total number of CPU cycles and CPI increase with operating frequency. The CPU clock period decreases while average DRAM access latency remains approximately constant in absolute time. Consequently, a CPU waiting for a DRAM response spends more cycles stalled.
- **CPU model comparison.** MinorCPU consistently achieves lower execution times and CPI values, consistent with its ability to overlap instructions in its pipeline. TimingSimpleCPU exhibits better relative frequency scaling, as its CPI increases proportionally less than that of MinorCPU.

The CPU performance equation relates execution time to instruction count, CPI and clock frequency.

$$
T_{CPU}=\frac{IC\cdot CPI}{f_{CPU}}
$$

Since the instruction count remains constant, the observed increase in CPI partially offsets the performance improvement achieved by increasing CPU frequency, preventing linear performance scaling.

**Supporting evidence from memory latency statistics**

| CPU Model | Frequency | Average DRAM access latency (ns) | Equivalent CPU cycles |
|---|---:|---:|---:|
| MinorCPU | 1 GHz | 25.79 | 25.79 |
| MinorCPU | 2 GHz | 25.49 | 50.97 |
| MinorCPU | 3 GHz | 24.85 | 74.64 |
| TimingSimpleCPU | 1 GHz | 25.68 | 25.68 |
| TimingSimpleCPU | 2 GHz | 25.39 | 50.78 |
| TimingSimpleCPU | 3 GHz | 25.12 | 75.43 |

*Equivalent CPU cycles were calculated by dividing `system.mem_ctrls.dram.avgMemAccLat` by `system.cpu_clk_domain.clock`, both expressed in ticks. At 3 GHz, gem5 used a clock period of 333 ticks.*

Average DRAM access latency remains between 24.85 and 25.79 ns. Expressed in CPU clock cycles, the corresponding latency approximately triples as the operating frequency increases from 1 GHz to 3 GHz.

### 3.c.ii Memory technology variation

In the second experiment, the CPU operating frequency was maintained at 2 GHz, while three different memory configurations were evaluated.

| CPU Model | Memory technology | Execution time (μs) | CPU cycles | CPI | Execution time reduction |
|---|---|---:|---:|---:|---:|
| MinorCPU | `DDR3_1600_8x8` (baseline) | 236.345 | 472,689 | 2.1121 | — |
| MinorCPU | `DDR3_2133_8x8` | 232.973 | 465,945 | 2.0819 | 1.427% |
| MinorCPU | `DDR4_2400_8x8` | 235.055 | 470,109 | 2.1005 | 0.546% |
| TimingSimpleCPU | `DDR3_1600_8x8` (baseline) | 320.781 | 641,562 | 2.8666 | — |
| TimingSimpleCPU | `DDR3_2133_8x8` | 317.186 | 634,372 | 2.8345 | 1.121% |
| TimingSimpleCPU | `DDR4_2400_8x8` | 319.079 | 638,158 | 2.8514 | 0.531% |

**Observations and justification**

- **Limited performance improvement.** Changing the memory technology produces relatively small performance improvements for both CPU models. The maximum execution time reduction reaches approximately 1.43% for MinorCPU and 1.12% for TimingSimpleCPU.
- **Cache efficiency.** The short summation loop repeatedly fetches the same four instructions. As the disassembly in Question 3.d shows, the loop keeps its variables in registers and performs no data loads or stores per iteration. Consequently, increasing the number of iterations adds little demand for main memory.
- **Memory technology comparison.** DDR3-2133 achieves the lowest execution time and CPI for both CPU models. Although DDR4-2400 provides a higher nominal data transfer rate, DDR3-2133 delivers lower average access latency in these runs.

**Supporting evidence from cache and memory statistics**

| CPU Model | Memory technology | L1I miss rate | L1D miss rate | Average DRAM latency (ns) |
|---|---|---:|---:|---:|
| MinorCPU | DDR3-1600 | 0.6491% | 6.9602% | 25.49 |
| MinorCPU | DDR3-2133 | 0.6491% | 6.9534% | 22.71 |
| MinorCPU | DDR4-2400 | 0.6491% | 6.9461% | 24.49 |
| TimingSimpleCPU | DDR3-1600 | 0.2113% | 6.5340% | 25.39 |
| TimingSimpleCPU | DDR3-2133 | 0.2113% | 6.5340% | 22.91 |
| TimingSimpleCPU | DDR4-2400 | 0.2113% | 6.5340% | 24.27 |

For each processor, the cache miss rates remain practically unchanged across memory configurations. The L1 instruction miss rate stays below 0.65%, while the L1 data miss rate ranges from 6.53% to 6.96%. The latter percentage applies only to data cache accesses. In the baseline runs, MinorCPU recorded 1,026 misses across 14,741 data accesses and TimingSimpleCPU recorded 949 misses across 14,524 data accesses. This limited number of data misses helps explain the small overall benefit of reducing DRAM latency.

**Why DDR3-2133 outperforms DDR4-2400**

The following memory timing parameters were obtained from the `config.ini` files.

| Memory parameter | DDR3-1600 | DDR3-2133 | DDR4-2400 |
|---|---:|---:|---:|
| `tCK` — Memory clock period | 1.250 ns | 0.938 ns | 0.833 ns |
| `tCL` — CAS latency | 13.75 ns | 13.09 ns | 14.16 ns |
| `tRCD` — Row activation to column access delay | 13.75 ns | 13.09 ns | 14.16 ns |

Although DDR4-2400 has the shortest memory clock period, DDR3-2133 has the lowest absolute CAS and row activation delays.

For a simplified read requiring row activation followed by a column access, the delay from activation to the first data is approximately

$$
T_{read}\approx t_{RCD}+t_{CL}
$$

| Memory technology | Simplified read latency |
|---|---:|
| DDR3-1600 | 27.50 ns |
| DDR3-2133 | 26.18 ns |
| DDR4-2400 | 28.32 ns |

Actual DRAM latency also depends on row-buffer hits, precharging, refresh operations, queuing and other timing constraints, so these simplified values differ from the measured averages.

- **Bandwidth** determines how much data can be transferred per unit of time.
- **Latency** determines how long a particular memory request takes to be serviced.

The summation program generates relatively little main memory traffic and therefore has limited opportunity to exploit the additional bandwidth offered by DDR4-2400.

### Overall conclusion

CPU frequency has a substantially greater impact on execution performance than memory technology for this summation program. Raising the CPU frequency from 1 to 3 GHz more than doubles performance for both processors, whereas changing memory technology at 2 GHz reduces execution time by at most 1.43%. MinorCPU achieves the lower execution time in every matched configuration, while TimingSimpleCPU gains more proportionally from the frequency increase.

## 3.d Impact of input size and compiler optimization on instruction count

- *Used script: `Question_3/Q3d/Q3d_script.sh`*
- *Results: Inside `Q3d/`*

The summation program was executed using MinorCPU for three different input sizes and two compiler optimization levels (`-O2` and `-O0`), keeping all other simulation parameters identical.

| Optimization | Input | `simInsts` | CPU cycles | CPI |
|---|---|---:|---:|---:|
| `-O2` | N | 223,793 | 471,097 | 2.1051 |
| `-O2` | 2N | 357,788 | 672,619 | 1.8799 |
| `-O2` | 4N | 625,764 | 1,074,035 | 1.7164 |
| `-O0` | N | 458,082 | 707,479 | 1.5444 |
| `-O0` | 2N | 826,542 | 1,143,289 | 1.3832 |
| `-O0` | 4N | 1,563,448 | 2,014,073 | 1.2882 |

### Determination of α and β

The relationship between instruction count and input size is approximated through the following expression:

$$
simInsts(N)\approx\alpha N+\beta
$$

- **α** represents the number of instructions executed per loop iteration.
- **β** represents the approximately constant instruction overhead outside the loop, including program initialization, argument processing, output and termination.

The coefficients were calculated using linear least-squares regression over the three experimental measurements for each optimization level.

| Optimization | α | β | Approximate equation |
|---|---:|---:|---|
| `-O2` | 4.0003 | 89,805 | $4N+89805$ |
| `-O0` | 11.0003 | 89,629 | $11N+89629$ |

### Verification of α through disassembly

The loop disassembly obtained using `aarch64-linux-gnu-objdump -d` confirms the experimentally calculated coefficients.

**Optimized implementation (`-O2`)**

```asm
400690:  add  x2, x2, x0
400694:  add  x0, x0, #0x1
400698:  cmp  x1, x0
40069c:  b.ne 400690
```

**Unoptimized implementation (`-O0`)**

```asm
40084c:  ldr  x1, [sp, #32]
400850:  ldr  x0, [sp, #40]
400854:  add  x0, x1, x0
400858:  str  x0, [sp, #32]
40085c:  ldr  x0, [sp, #40]
400860:  add  x0, x0, #0x1
400864:  str  x0, [sp, #40]
400868:  ldr  x1, [sp, #40]
40086c:  ldr  x0, [sp, #48]
400870:  cmp  x1, x0
400874:  b.le 40084c
```

With `-O2`, the compiler maintains loop variables in registers, requiring only 4 instructions per iteration. With `-O0`, five additional loads and two stores access stack-allocated variables, increasing the instruction count to 11 instructions per iteration. Both values agree with the calculated α coefficients.

### Comparison of β with Hello World

| Optimization | β | Hello World `simInsts` | Relative difference |
|---|---:|---:|---:|
| `-O2` | 89,805 | 89,046 | 0.852% |
| `-O0` | 89,629 | 89,049 | 0.651% |

The relative difference remains below 1%, indicating that most of the constant overhead originates from common C runtime initialization, standard library routines and program termination. The additional instructions in the summation program arise from argument processing, `strtol()`, input validation and numerical output formatting.

### Impact of compiler optimization

- **α:** Disabling optimizations increases α from 4 to 11 due to additional memory access instructions.
- **β:** Remains practically unchanged, since most of the fixed overhead originates from precompiled runtime and library routines.
- **CPI:** The unoptimized implementation exhibits a lower CPI despite requiring more execution cycles. The approximate cycles per iteration can be calculated as:

$$
Cycles_{iteration}\approx\frac{Cycles(4N)-Cycles(N)}{3N}
$$

| Metric | `-O2` | `-O0` |
|---|---:|---:|
| Instructions per iteration | 4 | 11 |
| Cycles per iteration | ≈ 6 | ≈ 13 |
| Loop CPI | ≈ 1.50 | ≈ 1.18 |

Compiler optimization reduces the instruction count proportionally more than the cycle count, resulting in a higher CPI. Nevertheless, `-O2` achieves better overall execution performance, reaching a 1.875× speedup for 4N. Additionally, CPI decreases with increasing input size for both implementations because the fixed, higher-CPI execution overhead becomes progressively less significant.