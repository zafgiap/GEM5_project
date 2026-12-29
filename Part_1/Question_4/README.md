# PART 1 - Question 4

## 4.a – ARM simulation with the gem5 standard library

We adapted the [standard library](https://www.gem5.org/documentation/gem5-stdlib/overview) example `arm-hello.py` to run ARM programs in syscall emulation (SE) mode. We replaced the Timing CPU with one ARM MinorCPU core and added private L1 instruction and data caches backed by a unified L2 cache. The system uses fixed 512 MiB of single-channel DDR3-1600 memory and a fixed 1 GHz board clock.

The configurable simulated options are:
- `--cpu-freq:` CPU frequency
- `--l1i-size:` L1 instruction cache size
- `--lid-size:` L1 data cache size
- `--l2-size:`  L2 public cache size

The script uses `argparse` to read them. It passes everything after the executable path to the program, so we can supply our value of N directly.

### How to use

Run the same exact command with **Question 3.a** and in the simulation script pass the path for the new `my_se.py`. Below follows a usage example:

```bash
./build/ARM/gem5.opt -d ./gem5_project/Q4a/results \
    ./gem5_project/Q4a/my_se.py \
    --cpu-freq 2GHz --l1i-size 32KiB --l1d-size 32KiB --l2-size 2MiB \
    ./gem5_project/Q3a/gem5_sum 33495
```

## 4.b — Comparing the standard library and legacy SE configurations

- *Used script: `Question_4/Q4b/Q4b_script.sh`*
- *Results: Inside `Q4b/`*

Both runs meet the matching requirements of 4.b. The simulated time, CPI and all three cache miss rates differ. The custom configuration uses **1.27% fewer ticks** and has **1.40% lower CPI** relative to `se.py`.

### Common settings used in both config.ini files

| Setting | Value in both runs |
|---|---|
| Workload (`cmd`) | `/home/student/gem5/gem5_project/Q3a/gem5_sum 33495` |
| Processor | One ARM MinorCPU (`BaseMinorCPU` with `ArmISA`), one thread |
| CPU clock | 2 GHz (500 ticks per cycle) |
| System clock | 1 GHz (1,000 ticks per cycle) |
| L1 instruction / L1 data | 32 KiB each (32,768 bytes each) |
| Unified L2 | 2 MiB (2,097,152 bytes) |
| Cache line / replacement policy | 64 bytes / LRU at all three caches |
| Main memory | 512 MiB (`mem_ranges=0:536870912`), timing mode |
| DRAM | Single-channel DDR3-1600, two ranks, eight ×8 devices per rank, `tCK=1250` ticks |

Both runs use 10¹² ticks per second. The controller and DRAM parameters agree after matching equivalent object paths. The CPU and system clocks match, but the caches use different clock domains.

### Results from stats.txt

| Statistic | `my_se.py` | `se.py` | Difference (custom − legacy) |
|---|---:|---:|---:|
| `simTicks` | 258,425,500 | 261,751,000 | −3,325,500 |
| CPU CPI | 2.306166 | 2.338952 | −0.032786 |
| L1 instruction miss rate | 0.6260% | 0.6521% | −0.0261 pp |
| L1 data miss rate | 3.1508% | 7.0590% | −3.9082 pp |
| L2 miss rate | 57.7059% | 95.0030% | −37.2971 pp |
| CPU cycles | 516,851 | 523,502 | −6,651 |
| `simInsts` | 224,117 | 223,819 | +298 |

Rates use `overallMissRate::total` at each cache. The L2 rate counts only accesses reaching L2. The custom run recorded 981 misses in 1,700 L2 accesses, compared with 1,559 in 1,641 for the legacy run.

Both runs used the same executable path and argument. Their instruction counts differ by 298, which could be due to the dedicated hardware prefetcher that the custom script uses by default. The cycle counts independently reproduce both tick totals when multiplied by 500.

### Configuration differences

We ran the following command from the directory containing the two result folders.

```bash
diff -u results_my_script/config.ini results_se_script/config.ini
```

The raw diff includes changes in object names and order. We matched equivalent sections before comparing parameter values, including `board.processor.cores.core` with `system.cpu` and `board.memory.mem_ctrl` with `system.mem_ctrls`.

**Processor.** No CPU core parameter differences were found after matching object references. The MinorCPU pipeline, functional units, branch predictor, ISA, MMU and TLB settings agree. The legacy configuration places the L1 caches under `system.cpu`, while the custom configuration places them under `board.cache_hierarchy`. The process parameter `workload.gid` differs (100 vs 1001). This is a process setting, separate from the CPU hardware.

**Memory subsystem.** The following table lists the hardware differences. Latencies are expressed in cycles of the component's own clock.

| Component | Parameter | `my_se.py` | `se.py` |
|---|---|---:|---:|
| L1I, L1D, L2 and L2 bus | `clk_domain` | System, 1 GHz | CPU, 2 GHz |
| L1I and L1D | `assoc` | 8-way | 2-way |
| L1I and L1D | `tag_latency`, `data_latency`, `response_latency` | 1 each | 2 each |
| L1I and L1D | `mshrs` | 16 | 4 |
| L1I only | `is_read_only` | false | true |
| L1I only | `writeback_clean` | false | true |
| L2 | `assoc` | 16-way | 8-way |
| L2 | `tag_latency`, `data_latency` | 10 each | 20 each |
| L2 | `response_latency` | 1 | 20 |
| L1I, L1D and L2 | `prefetcher` | StridePrefetcher | None |
| Main memory bus | `width` | 64 bytes | 16 bytes |
| Main memory bus | `default` | Bad-address responder | Unset |

Other system settings also differ. The custom run has `exit_on_work_items=true`, `m5ops_base=4294901760` and no path redirects. The legacy run has `exit_on_work_items=false`, `m5ops_base=0` and three path redirects.

### Interpretation

- **Cache timing.** One cycle at 1 GHz lasts 1 ns, while one cycle at 2 GHz lasts 0.5 ns. Both runs therefore have the same individual L1 latency settings in time (1 ns each) and the same L2 tag and data latencies (10 ns each). The L2 response latency differs substantially at 1 ns versus 10 ns which, combined with the high associativity of the custom L2 cache, could explain the lower L2 miss-rate and the slight performance improvement of the program execution.
- **Miss rates.** Higher associativity can reduce conflict misses. The custom run also recorded 545 useful L1D prefetches and 673 useful L2 prefetches. Its L1I prefetcher issued no requests. The larger L1 miss tracking capacity allows more outstanding misses.
- **Memory traffic.** The lower L2 miss rate did not translate into fewer DRAM reads. The custom run recorded 1,687 DRAM reads, including 794 attributed to prefetchers, versus 1,559 total reads for the legacy run. This helps explain why the large difference in L2 miss rate should not be interpreted as a proportional speedup.

Several settings changed together, so these runs cannot isolate the contribution of any single parameter.