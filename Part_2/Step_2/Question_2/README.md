# Part 2 - Step 2 - Question 2 - How cache settings affected CPI

**The most effective single change depended on the benchmark:**

- For `jacobi2d`, increasing L2 from 2 to 4 MiB reduced CPI by **51.59%**, consistent with the high L2 miss rate observed in Step 1.
- For `gapbs_pr`, doubling L1 data capacity from 64 to 128 KiB reduced CPI by **18.35%**, consistent with the high L1 data miss rate observed in Step 1.
- Both benefited from 128 B cache lines.

## Comparing the 20 configurations

Read the following notes to better understand the graphs:

- **Our reference used a 2 GHz MinorCPU, two 64 KiB 4-way L1 caches, a 2 MiB 8-way L2 and 64 B lines**
- The **#16 assignment example** refers to the **page 11** example configuration
- Rows 2–15 change one setting at a time. Rows 16–20 change several settings, so we use them to compare complete designs.

CPI change = 100 × (run CPI / reference CPI − 1). A negative value means better performance. Percentages in the graphs are rounded to two decimal places for CPI changes.

> [!NOTE]
> Since all simulations use the same CPU frequency (2 GHz) and execute approximately 100 million instructions, CPI provides a consistent performance metric across configurations. A lower CPI indicates better performance!

### 1. L1 instruction cache

Instruction miss rates stayed below 0.01% across all runs. The frequently repeated loops appear to fit even in the 32 KiB cache. Increasing L1I from 32 to 64 to 128 KiB left CPI unchanged at **4.502545** for `jacobi2d` and **5.520303** for `gapbs_pr`. Changing L1I associativity from 1 to 8 ways also had negligible impact.

![L1 instruction miss rate and CPI](plots/L1I_miss_rate.png)

### 2. L1 data cache

For **`jacobi2d`**, increasing L1D from 32 to 128 KiB barely changed CPI (4.503017 to 4.502545). Line size mattered more. With 32, 64 and 128 B lines, the L1D miss rate fell from **12.77% to 6.40% to 3.20%**. Each larger line brings in more neighbouring matrix elements that the loop can use. Doubling the reference line size reduced CPI by **25.04%**.

For **`gapbs_pr`**, increasing L1D from 32 to 64 to 128 KiB reduced the miss rate from **36.18% to 29.14% to 18.61%**. CPI fell from **6.1994 to 5.5203 to 4.5072**. The larger cache appears to retain more graph data between accesses. Moving from direct-mapped to 4-way L1D reduced CPI from 5.6903 to 5.5203, consistent with fewer conflict misses. Moving to 8 ways gave only a further 0.36% reduction. L1D associativity had little effect on `jacobi2d`.

![L1 data miss rate and CPI](plots/L1D_miss_rate.png)

### 3. L2 cache

For **`jacobi2d`**, increasing L2 from 512 KiB to 2 MiB gave no improvement. Nearly every L2 access still missed, and CPI rose slightly from 4.4928 to 4.5025. At **4 MiB**, the L2 miss rate fell to **2.89%** and CPI dropped to **2.1795**. This suggests that 4 MiB could retain data between matrix passes that the smaller caches evicted before reuse.

For **`gapbs_pr`**, doubling L2 from 2 to 4 MiB reduced CPI by only **0.13%** (5.5203 to 5.5131). Doubling the line size from 64 to 128 B was more useful. The L1D miss rate barely changed, but the L2 miss rate fell from **10.42% to 5.21%** and CPI fell by **12.10%**. Even with irregular graph accesses, some nearby data was useful. Changing L2 associativity from 2 to 16 ways had little effect on either benchmark.

![L2 miss rate and CPI](plots/L2_miss_rate.png)

## Best measured configurations

The combined run tied the largest configuration with 128 B lines in both benchmarks at the reported CPI precision. The combined settings achieved the same performance with less L1 capacity.

| Benchmark | L1I | L1D | L2 | Line | Reference CPI | Best CPI | CPI reduction |
|---|---|---|---|---|---:|---:|---:|
| `jacobi2d` | 64 KiB, 4-way | 64 KiB, 4-way | 4 MiB, 8-way | 128 B | 4.502545 | 2.084463 | 53.70% |
| `gapbs_pr` | 64 KiB, 8-way | 128 KiB, 8-way | 4 MiB, 16-way | 128 B | 5.520303 | 3.820842 | 30.79% |

## Reproduce the graphs

To regenerate the four plots without rerunning gem5, open PowerShell in the **`GEM5_project`** root directory. If Matplotlib is missing, install it first.

```powershell
python -m pip install matplotlib
```

Run the plotting script from the same directory.

```powershell
python .\Part_2\Step_2\Question_2\benchmark_mem_test_plot.py .\Part_2\Step_2\P2_S2_benchmark_mem_res --out .\Part_2\Step_2\Question_2\plots
```

The script reads `ranked.csv` from the `jacobi2d` and `gapbs_pr` subfolders and saves all four PNG files in `Part_2/Step_2/Question_2/plots`. It creates the output folder if needed.
