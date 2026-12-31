# PART 2 - Step 1 - Question 1 – Memory Subsystem Configuration

By examining the `config.ini` and `config.json` files of all five benchmarks (*see Part_2/Step_1/P2_benchmark_res*), we verified that the same memory subsystem configuration was used in every simulation.

### Cache Configuration

| Cache | Size | Associativity | Cache Line Size |
|---|---:|---:|---:|
| L1 Instruction Cache | 32 KiB | 2-way | 64 B |
| L1 Data Cache | 64 KiB | 2-way | 64 B |
| L2 Unified Cache | 2 MiB | 8-way | 64 B |

### Main Memory Configuration

| Parameter | Value |
|---|---|
| Memory Type | DDR3_1600_8x8 |
| Memory Capacity | 512 MiB |
| Memory Channels | 1 |
| Memory Ranks | 2 |

The above parameters can be located in the following sections of `config.ini`:

| Section | Relevant Parameters |
|---|---|
| `[system.cpu.icache]` | `size`, `assoc` |
| `[system.cpu.dcache]` | `size`, `assoc` |
| `[system.l2]` | `size`, `assoc` |
| `[system]` | `cache_line_size`, `mem_ranges` |
| `[system.mem_ctrls.dram]` | `tCK`, `device_bus_width`, `devices_per_rank`, `ranks_per_channel` |