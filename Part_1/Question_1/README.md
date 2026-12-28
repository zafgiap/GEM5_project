## PART 1 - Question 1
The simulation script `starter_se.py` is used in the `Hello World` example and passes the simulation options to the `GEM5` engine. More or less it performs the following:

- Sets the chosen predefined CPU configuration
- Argument parsing and default parameter values
- Construction of the simulated hardware
- Assignment of programs to CPU cores (*The current script requires exactly one program per simulated CPU core!*)
- Simulation mode, initialization, execution and process exit handling

The cache system is specified together with the selected CPU. The current script gives 4 CPU options and their corresponding cache configurations: **atomic**, **minor**, **hpi** and **o3** (*see lines 64-74 - `starter_se.py`*).

### Hello World
For the `Hello World` program execution/emulation the `starter_se.py` simulation script was used with the `--cpu="minor"` option. The rest of the options where left as defaults.

**Simulation script arguments** (*from `starter_se.py`*):

| Argument | Value | Default |
|---|---|---|
| **args.cpu** | `"minor"` | No |
| **args.cpu_freq** | `"4GHz"` | Yes |
| **args.num_cores** | `1` | Yes |
| **args.mem_type** | `"DDR3_1600_8x8"` | Yes |
| **args.mem_channels** | `2` | Yes |
| **args.mem_ranks** | `None` | Yes |
| **args.mem_size** | `"2GiB"` | Yes |
| **args.commands_to_run** | `["tests/test-progs/hello/bin/arm/linux/hello"]` | No |

**System configuration** (`starter_se.py`):

| Parameter | Value |
|---|---|
| **cpu_class** | `MinorCPU` |
| **cpu_voltage** | `"1.2V"` |
| **mem_mode** | `"timing"` |
| **want_caches** | `True` |
| **last_cache_level** | `2` |
| **full_system** | `False` |

**System configuration** (`devices.py`):

| Parameter | Value |
|---|---|
| **cache_line_size** | `64` |

**L1 Instruction Cache** (`devices.py`, *lines 49-56*):

| Parameter | Value |
|---|---|
| **L1I.size** | `"48KiB"` |
| **L1I.assoc** | `3` |
| **L1I.tag_latency** | `1` |
| **L1I.data_latency** | `1` |
| **L1I.response_latency** | `1` |
| **L1I.mshrs** | `4` |
| **L1I.tgts_per_mshr** | `8` |

**L1 Data Cache** (`devices.py`, *lines 59-67*):

| Parameter | Value |
|---|---|
| **L1D.size** | `"32KiB"` |
| **L1D.assoc** | `2` |
| **L1D.tag_latency** | `2` |
| **L1D.data_latency** | `2` |
| **L1D.response_latency** | `1` |
| **L1D.mshrs** | `16` |
| **L1D.tgts_per_mshr** | `16` |
| **L1D.write_buffers** | `16` |

**L2 Unified Cache** (`devices.py`, *lines 70-79*):

| Parameter | Value |
|---|---|
| **L2.size** | `"1MiB"` |
| **L2.assoc** | `16` |
| **L2.tag_latency** | `12` |
| **L2.data_latency** | `12` |
| **L2.response_latency** | `5` |
| **L2.mshrs** | `32` |
| **L2.tgts_per_mshr** | `8` |
| **L2.write_buffers** | `8` |
| **L2.clusivity** | `"mostly_excl"` |