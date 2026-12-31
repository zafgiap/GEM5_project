# PART 2 - Step 1 - Question 2 – Benchmark Results and Comparison

All five benchmarks were executed using the MinorCPU model at 2 GHz, with an instruction limit of 100 million (`-I 100000000`).

### Simulation Statistics

The following statistics were extracted from each benchmark's `stats.txt` file.

| Metric | gem5 Statistic |
|---|---|
| Execution Time | `simSeconds` |
| Cycles Per Instruction (CPI) | `system.cpu.cpi` |
| L1 Data Cache Miss Rate | `system.cpu.dcache.overallMissRate::total` |
| L1 Instruction Cache Miss Rate | `system.cpu.icache.overallMissRate::total` |
| L2 Cache Miss Rate | `system.l2.overallMissRate::total` |
| Executed Instructions | `simInsts` |

### Benchmark Results

| Benchmark | Execution Time (s) | CPI | L1D Miss Rate | L1I Miss Rate | L2 Miss Rate | Instructions |
|---|---:|---:|---:|---:|---:|---:|
| bzip2 | 0.078034 | 1.560685 | 3.3437% | 0.0041% | 1.5704% | 100,000,000 |
| gapbs_pr | 0.277726 | 5.554522 | 29.5517% | 0.0079% | 10.2845% | 100,000,001 |
| sha | 0.052273 | 1.045458 | 0.0098% | 0.0037% | 93.1902% | 100,000,000 |
| qsort | 0.058642 | 1.172838 | 0.0677% | 0.0036% | 95.4964% | 100,000,000 |
| jacobi2d | 0.225151 | 4.503017 | 6.4031% | 0.0017% | 99.9980% | 100,000,000 |

### Graphical Comparison

![Benchmark Results](benchmark_results.png)

### Observations

- **Execution Time and CPI:** Since all benchmarks execute approximately the same number of instructions at the same CPU frequency, execution time is directly proportional to CPI, according to the following equation:

$$
T_{execution} = \frac{Instructions \times CPI}{CPU\ Frequency}
$$

- **L1 Instruction Cache:** All benchmarks exhibit extremely low instruction miss rates (below 0.01%), indicating high instruction locality.

- **gapbs_pr:** Exhibits the highest CPI and execution time, along with the highest L1 data cache miss rate (29.55%). Frequent accesses to lower memory levels contribute to increased execution time.

- **jacobi2d:** Exhibits the second-highest CPI and execution time. Its L2 miss rate reaches almost 100%, meaning that practically every L2 access results in a miss.

- **sha and qsort:** Achieve the lowest execution times and CPI values despite their high L2 miss rates. Their extremely low L1 data cache miss rates significantly limit the number of accesses reaching the L2 cache.

- **bzip2:** Exhibits moderate performance, with a relatively low L1 data cache miss rate and the lowest L2 miss rate among all benchmarks.

### L2 Miss Rate Interpretation

To better understand the relationship between L2 miss rates and execution time, we also examine the absolute number of L2 accesses and misses.

| Benchmark | L2 Accesses | L2 Misses | L2 Miss Rate |
|---|---:|---:|---:|
| bzip2 | 1,227,445 | 19,276 | 1.5704% |
| gapbs_pr | 11,623,147 | 1,195,387 | 10.2845% |
| sha | 1,909 | 1,779 | 93.1902% |
| qsort | 13,478 | 12,871 | 95.4964% |
| jacobi2d | 1,798,295 | 1,798,259 | 99.9980% |

We observe that a high L2 miss rate does not necessarily imply poor performance. For example, although sha has an L2 miss rate of 93.19%, it experiences only 1,779 L2 misses, while gapbs_pr experiences 1,195,387 misses despite its considerably lower L2 miss rate of 10.28%.

Therefore, both the miss rate and the absolute number of cache accesses must be considered when evaluating the impact of the memory subsystem on processor performance.