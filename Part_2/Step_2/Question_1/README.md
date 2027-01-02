# Part 2 - Step 2 - Question 1 - Selecting cache configurations

For each benchmark, we defined the best configuration as the one with the **lowest CPI** among those tested. We kept MinorCPU at **2 GHz** in every run to allow comparisons with Step 1. The combined L1 instruction and data cache capacity never exceeded **256 kB**, and L2 capacity never exceeded **4 MB**, per the excercise instructions.

## Why we focused on L1 data and L2

The chart in **Step 1, Question 2** showed that both benchmarks rarely missed in the L1 instruction cache. Data misses were much more frequent.

| Benchmark at 2 GHz | L1 instruction miss rate | L1 data miss rate | L2 miss rate |
|---|---:|---:|---:|
| `jacobi2d` | 0.0017% | 6.4031% | 99.9980% |
| `gapbs_pr` | 0.0079% | 29.5517% | 10.2845% |

- **L1 instruction size.** Both benchmarks reuse instructions in loops. With miss rates below 0.01%, we expected little benefit from allocating more than half the L1 budget to instructions.
- **L1 data size.** With miss rates of roughly 6% and 30%, we tested whether doubling L1D from 64 to 128 kB would reduce trips to L2. We included 32 kB for comparison.
- **L2 size.** Almost every L2 access missed for `jacobi2d`. For `gapbs_pr`, the separate 1 GHz run in Step 1, Question 3 recorded about 1.2 million L2 misses. We therefore explored capacities up to maximum allowed 4 MB.
- **Associativity.** We tested whether higher associativity could reduce conflict misses and lower CPI. We excluded values above 8 ways for L1 and 16 ways for L2 because we expected diminishing returns and we also wanted to keep the hardware complexity as low as possible in order to give realistic results.
- **Cache line size.** Larger lines may fetch several neighbouring matrix elements that `jacobi2d` needs. Smaller lines may transfer fewer unused bytes during the irregular graph accesses of `gapbs_pr`. We tested half and twice the standard 64 B line size.

## How we limited the number of simulations

| Parameter | Low | Reference | High |
|---|---:|---:|---:|
| L1 instruction size | 32 kB | 64 kB | 128 kB |
| L1 instruction associativity | 1-way | 4-way | 8-way |
| L1 data size | 32 kB | 64 kB | 128 kB |
| L1 data associativity | 1-way | 4-way | 8-way |
| L2 size | 512 kB | 2 MB | 4 MB |
| L2 associativity | 2-way | 8-way | 16-way |
| Cache line size | 32 B | 64 B | 128 B |

Testing all combinations of these values would require 3⁷ = 2,187 runs per benchmark. We selected **20 configurations per benchmark** which means **a total of 20 + 20 = 40 simulation runs**.

1. **Runs 1–15.** We ran the reference configuration once, then changed one parameter at a time to its low and high values. This isolated each parameter’s effect on CPI at the reference settings.
2. **Runs 16–19.** We tested the assignment’s example and three configurations with all cache sizes and associativities at their highest selected values, one for each line size. This let us check whether the effect of line size changed with larger, more associative caches.
3. **Run 20.** For each benchmark, we combined the settings that individually gave the lowest CPI in runs 1–15 and tested them together. This checked whether their benefits carried over when several parameters changed at once.

*This approach identifies the best configuration we tested for each benchmark. Other combinations may achieve a lower CPI.*
