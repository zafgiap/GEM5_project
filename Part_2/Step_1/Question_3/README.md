# PART 2 - Step 1 - Question 3 – CPU frequency and execution time

A **clock domain** is a group of components that use the same clock. Its `.clock` value in `stats.txt` tells us how many simulation ticks one cycle takes. Here, one tick is 1 ps, so 1,000 ticks per cycle means 1 GHz and 500 means 2 GHz.

We compared all four frequencies for both benchmarks. At each frequency, bzip2 and gapbs_pr reported the same two clock periods.

| CPU frequency | `system.clk_domain.clock` (ticks) | `system.cpu_clk_domain.clock` (ticks) |
|---|---:|---:|
| 1 GHz | 1,000 | 1,000 |
| 2 GHz (default) | 1,000 | 500 |
| 3 GHz (F) | 1,000 | 333 |
| 4 GHz | 1,000 | 250 |

Only the CPU clock period changes because `--cpu-clock` sets the CPU domain independently of the system domain. The system clock stays at its default 1 GHz.

## 3.1 Which components use each clock according to the 1 GHz `config.json`?

**The 1 GHz results alone cannot distinguish the two clocks by speed.** Both take 1,000 ticks per cycle. Instead, we checked the `clk_domain` field of each component in the 1 GHz `config.json` files. For example, the L2 cache points to `system.cpu_clk_domain`, while the memory bus points to `system.clk_domain`. We verified the same assignments in all eight runs:

| Clock domain | Components that use it | At `--cpu-clock=4GHz` |
|---|---|---|
| `system.cpu_clk_domain` | MinorCPU, both L1 caches, the bus connecting L1 to L2 (`tol2bus`) and the L2 cache | 4 GHz |
| `system.clk_domain` | Main memory bus (`membus`), memory controller and DRAM interface | 1 GHz |

## 3.2 Why use separate clock domains?

At 4 GHz the CPU and caches complete four clock cycles during one memory bus cycle. This lets us vary CPU and cache speed while keeping memory timing unchanged. DRAM has its own cycle time, `tCK` = 1.25 ns (800 MHz), in every run.

## 3.3 What frequency would a second CPU use?

A second CPU added with the same `se.py` configuration would share the first CPU's clock domain and run at the same frequency.

## 3.4 How does execution time change with frequency? Is scaling perfect?

Simulated execution times come from `simSeconds`. Speedups use each benchmark's 1 GHz run as the baseline.

| CPU frequency | bzip2 (ms) | bzip2 speedup | gapbs_pr (ms) | gapbs_pr speedup | Ideal speedup |
|---|---:|---:|---:|---:|---:|
| 1 GHz (*baseline*) | 155.140 | 1.00× | 488.935 | 1.00× | 1× |
| 2 GHz | 78.034 | 1.99× | 277.726 | 1.76× | 2× |
| 3 GHz | 52.314 | 2.97× | 207.252 | 2.36× | 3× |
| 4 GHz | 39.460 | 3.93× | 171.309 | 2.85× | 4× |

**Neither benchmark scales perfectly**, although `bzip2` comes very close to the ideal scaling. At 4 GHz, bzip2 approaches the ideal 4× speedup, while gapbs_pr reaches only 2.85×.

## 3.5 Why is scaling imperfect?

At 1 GHz, gapbs_pr recorded **1,195,387** L2 misses compared with **19,275** for bzip2. As the CPU speeds up, a fixed memory delay costs more CPU cycles. This helps explain why CPI rises from 4.89 to 6.85 for gapbs_pr and only from 1.55 to 1.58 for bzip2. So we can conclude that due to the fact that the main memory components belong to the **system clock domain**, an increase in the cpu frequency does not speed the main memory accesses and therefore these parts of the program cannot scale at all.

## 3.6 Does the measurement at F = 3 GHz support the proposed model?

We model execution time as $T(f) = A/f + B$, where $f$ is the CPU frequency in GHz. The first term ($A/f$) scales with the CPU clock. $B$ approximates the time that remains fixed, including memory stalls.

We fitted $A$ and $B$ using only the 1 and 4 GHz runs. For the independent 3 GHz test, we used the recorded 333-tick period ($f = 1000/333$ GHz).

| Benchmark | A (ms·GHz) | B (ms) | Predicted (ms) | Measured (ms) | Absolute relative error |
|---|---:|---:|---:|---:|---:|
| bzip2 | 154.240 | 0.900 | 52.262 | 52.314 | 0.10% |
| gapbs_pr | 423.501 | 65.434 | 206.460 | 207.252 | 0.38% |

Both predictions are within 0.4% of the measured times. The larger fixed component for **gapbs_pr** comes from the **many more main memory accesses** and explains its weaker scaling.
