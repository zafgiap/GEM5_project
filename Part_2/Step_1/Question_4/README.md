# PART 2 - Step 1 - Question 4 – Effect of faster DDR3 memory on bzip2

## Performance improvement

We reran `bzip2` (benchmark B) with `--mem-type=DDR3_2133_8x8`. Both runs used the same input, 2 GHz MinorCPU, cache configuration and 100 million instructions.

| Metric | DDR3_1600_8x8 (baseline) | DDR3_2133_8x8 |
|---|---:|---:|
| Simulated execution time | 78.034 ms | 78.004 ms |
| CPI | 1.560685 | 1.560086 |
| L2 accesses | 1,227,445 | 1,227,443 |
| L2 misses | 19,276 | 19,276 |
| L2 miss rate | 1.5704% | 1.5704% |
| Average L2 miss latency | 81.35 ns | 79.30 ns |

Faster RAM reduced execution time by **29.92 µs (0.038%)**, calculated from the unrounded `simTicks` values.

## Why was the improvement negligible?

With the default RAM (*DDR3_1600_8x8*), **98.43% of L2 accesses were hits**. The CPU could obtain that data from L2 without waiting for a DRAM read. Therefore the bandwidth improvement of the DRAM did not have that much of an impact on the total execution time of the program.

Faster RAM reduced the average time to service an L2 miss by **2.52%**, while the miss count stayed the same. Again, since these misses were rare, the shorter delay had little effect on total execution time.
