# PART 1 - Question 2

## 2.a

To evaluate the accuracy of our results in question 1 we will inspect specific sections of the `config.ini` and `config.json` files, which where produced at runtime from the example program.

### CPU
In `config.json`, the `system.cpu_cluster.cpus` array contains only one object, `cpus[0]`. Therefore we conclude that only one CPU core was created, matching the answer in **Question 1**.

| Characteristic | `config.ini` — Section & Value | `config.json` — Path & Value | Conclusion |
|---|---|---|---|
| **CPU model** | `[system.cpu_cluster.cpus]`<br>`type=BaseMinorCPU` | `system.cpu_cluster.cpus[0].type`<br>`"BaseMinorCPU"` | MinorCPU |
| **Architecture** | `[system.cpu_cluster.cpus.isa]`<br>`type=ArmISA` | `system.cpu_cluster.cpus[0].isa[0].type`<br>`"ArmISA"` | ARM |
| **CPU frequency** | `[system.cpu_cluster.clk_domain]`<br>`clock=250` | `system.cpu_cluster.clk_domain.clock`<br>`[250]` | 4 GHz |
| **Operating voltage** | `[system.cpu_cluster.voltage_domain]`<br>`voltage=1.2` | `system.cpu_cluster.voltage_domain.voltage`<br>`[1.2]` | 1.2 V |

### System Configurations
| Characteristic | `config.ini` — Section & Value | `config.json` — Path & Value | Conclusion |
|---|---|---|---|
| **Simulation mode** | `[root]`<br>`full_system=false` | `full_system`<br>`false` | Syscall Emulation (SE) |
| **Memory mode** | `[system]`<br>`mem_mode=timing` | `system.mem_mode`<br>`"timing"` | Timing |
| **System frequency** | `[system.clk_domain]`<br>`clock=1000` | `system.clk_domain.clock`<br>`[1000]` | 1 GHz |
| **CPU clock domain** | `[system.cpu_cluster.cpus]`<br>`clk_domain=system.cpu_cluster.clk_domain` | `system.cpu_cluster.cpus[0].clk_domain`<br>`"system.cpu_cluster.clk_domain"` | CPU clocked at 4 GHz |
| **Workload type** | `[system.workload]`<br>`type=ArmEmuLinux` | `system.workload.type`<br>`"ArmEmuLinux"` | ARM Linux emulation |

### Cache system
| Characteristic | `config.ini` — Section & Value | `config.json` — Path & Value | Conclusion |
|---|---|---|---|
| **L1 Instruction Size** | `[system.cpu_cluster.cpus.icache]`<br>`size=49152` | `system.cpu_cluster.cpus[0].icache.size`<br>`49152` | 48 KiB |
| **L1 Instruction Associativity** | `[system.cpu_cluster.cpus.icache]`<br>`assoc=3` | `system.cpu_cluster.cpus[0].icache.assoc`<br>`3` | 3-way |
| **L1 Data Size** | `[system.cpu_cluster.cpus.dcache]`<br>`size=32768` | `system.cpu_cluster.cpus[0].dcache.size`<br>`32768` | 32 KiB |
| **L1 Data Associativity** | `[system.cpu_cluster.cpus.dcache]`<br>`assoc=2` | `system.cpu_cluster.cpus[0].dcache.assoc`<br>`2` | 2-way |
| **L2 Size** | `[system.cpu_cluster.l2]`<br>`size=1048576` | `system.cpu_cluster.l2.size`<br>`1048576` | 1 MiB |
| **L2 Associativity** | `[system.cpu_cluster.l2]`<br>`assoc=16` | `system.cpu_cluster.l2.assoc`<br>`16` | 16-way |
| **Cache Line Size** | `[system]`<br>`cache_line_size=64` | `system.cache_line_size`<br>`64` | 64 Bytes |

### Memory
| Characteristic | `config.ini` — Section & Value | `config.json` — Path & Value | Conclusion |
|---|---|---|---|
| **Physical memory range** | `[system]`<br>`mem_ranges=0:2147483648` | `system.mem_ranges`<br>`["0:2147483648"]` | 2 GiB |
| **Memory channels** | `[system]`<br>`memories=system.mem_ctrls0.dram system.mem_ctrls1.dram` | `system.memories`<br>`["system.mem_ctrls0.dram", "system.mem_ctrls1.dram"]` | 2 channels |
| **Memory interface** | `[system.mem_ctrls0.dram]`<br>`type=DRAMInterface` | `system.mem_ctrls[0].dram.type`<br>`"DRAMInterface"` | DRAM |
| **Ranks per channel** | `[system.mem_ctrls0.dram]`<br>`ranks_per_channel=2` | `system.mem_ctrls[0].dram.ranks_per_channel`<br>`2` | 2 |
| **Devices per rank** | `[system.mem_ctrls0.dram]`<br>`devices_per_rank=8` | `system.mem_ctrls[0].dram.devices_per_rank`<br>`8` | 8 |
| **Device bus width** | `[system.mem_ctrls0.dram]`<br>`device_bus_width=8` | `system.mem_ctrls[0].dram.device_bus_width`<br>`8` | 8 bits |
| **DRAM period** | `[system.mem_ctrls0.dram]`<br>`tCK=1250` | `system.mem_ctrls[0].dram.tCK`<br>`1250` | 1.25 ns |

The working frequency of DRAM is:

$$
f_{DRAM}=\frac{1}{t_{CK}}=\frac{1}{1250\cdot 10^{-12}\ \text{s}}=800\ \text{MHz}
$$

The memory is a DDR (two data transfers per clock cycle), so the effective frequency is:

$$
f_{DRAM,\ effective}=2\cdot 800\ \text{MHz}=\boxed{1600\ \text{MHz}}
$$

The above calculation agrees with the `DDR3_1600_8x8` that was mentioned in `Question 1`

> [!WARNING]
> Same DRAM parameters are detected in the second memory controller (*ctrls[1]*)

## 2.b

Below we explain the meaning of some important information sections that reside inside the `stats.txt` file:

- `simSeconds = 0.000024 s:` The total execution time of the program on the simulated system, expressed in seconds
- `simTicks = 24,448,000:` The total number of simulation time units (ticks) elapsed during simulation. In our configuration, each tick corresponds to 1ps. Therefore, `simSeconds = simTicks * 10^(-12)`
- `simInsts = 5,020:` The total number of architectural instructions commited by the simulated processor
- `simOps = 5,825:` The total number of commited operations, including **micro-operations**
- `hostInstRate = 15,801 i/s:` The rate at which GEM5 simulates architectural instructions on the host machine, expressed in instructions per second. It represents the simulation speed, calculated as `simInsts / hostSeconds`

## 2.c

The total number of commited architectural instructions from the CPU, during the `Hello World` simulation are shown below:

| CPU statistic | Value | Corresponding global statistic |
|---|---:|---|
| `system.cpu_cluster.cpus.commitStats0.numInsts` | 5,020 | `simInsts = 5020` |
| `system.cpu_cluster.cpus.commitStats0.numOps` | 5,825 | `simOps = 5825` |

As we can see the CPU-level statistics are identical to their corresponding global statistics `simInsts` and `simOps` because the simulated system consists of a single CPU core executing a single thread.

The difference between the `simInsts` and `simOps` originates from the decomposition of certain architectural instructions into multiple **micro-operations**. This led the 5,020 architectural instructions to be converted into 5,825 commited operations, representing an increase of approximately **16.04%**.

For example one ARM istruction `LDM` (load Multiple) can be decomposed from the processor's pipeline into multiple individual load micro-operations!

## 2.d

The total number of accesses to the **L1 Data** and **L2** caches was obtained from the following statistics in `stats.txt`:

| Cache | Statistic | Total accesses |
|---|---|---:|
| L1 Data | `system.cpu_cluster.cpus.dcache.overallAccesses::total` | 2,161 |
| L2 | `system.cpu_cluster.l2.overallAccesses::total` | 479 |

If the total number of accesses where unavailable by the tool, it could be calculated indirectly using the number of cache hits and misses, since every cache access results in either a hit or a miss:

`Accesses = Hits + Misses`

- *L1 Data cache had 1,982 total hits and 179 total misses, so Accesses = 1,982 + 179 = 2,161*

Alternatively, the total number of accesses can be derived from the miss rate, provided that it is nonzero:

`Accesses = Misses/ MissRate`

- *L2 cache had 479 misses and 1 MissRate, so Accesses = 479 / 1 = 479*