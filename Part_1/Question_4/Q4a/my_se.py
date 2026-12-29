# Copyright (c) 2021-2025 The Regents of the University of California
# All rights reserved.
#
# Redistribution and use in source and binary forms, with or without
# modification, are permitted provided that the following conditions are
# met: redistributions of source code must retain the above copyright
# notice, this list of conditions and the following disclaimer;
# redistributions in binary form must reproduce the above copyright
# notice, this list of conditions and the following disclaimer in the
# documentation and/or other materials provided with the distribution;
# neither the name of the copyright holders nor the names of its
# contributors may be used to endorse or promote products derived from
# this software without specific prior written permission.
#
# THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS
# "AS IS" AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT
# LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR
# A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT
# OWNER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL,
# SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT
# LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE,
# DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY
# THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
# (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE
# OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.

"""Part 1, Q4.a. Run a local ARM binary in syscall emulation mode."""

import argparse
from pathlib import Path

from gem5.components.boards.simple_board import SimpleBoard
from gem5.components.cachehierarchies.classic.private_l1_shared_l2_cache_hierarchy import (
    PrivateL1SharedL2CacheHierarchy,
)
from gem5.components.memory import SingleChannelDDR3_1600
from gem5.components.processors.cpu_types import CPUTypes
from gem5.components.processors.simple_processor import SimpleProcessor
from gem5.isas import ISA
from gem5.resources.resource import BinaryResource
from gem5.simulate.simulator import Simulator
from gem5.utils.requires import requires

# 1. Read the simulation settings, then the program and its arguments.
parser = argparse.ArgumentParser(
    description="Run a local ARM program on one MinorCPU core.",
    formatter_class=argparse.ArgumentDefaultsHelpFormatter,
)
parser.add_argument("--cpu-freq", default="2GHz", help="CPU clock frequency")
parser.add_argument("--l1i-size", default="32KiB", help="L1 instruction cache size")
parser.add_argument("--l1d-size", default="32KiB", help="L1 data cache size")
parser.add_argument("--l2-size", default="2MiB", help="L2 cache size")
parser.add_argument("binary", type=Path, help="Path to the local ARM executable")
parser.add_argument("args", nargs=argparse.REMAINDER, help="Program arguments")
options = parser.parse_args()

if not options.binary.is_file():
    parser.error(f"Cannot find the executable: {options.binary}")

# 2. Build the ARM system with separate L1 caches and a unified L2.
requires(isa_required=ISA.ARM)
processor = SimpleProcessor(
    cpu_type=CPUTypes.MINOR,
    isa=ISA.ARM,
    num_cores=1,
    clk_freq=options.cpu_freq,
)
cache_hierarchy = PrivateL1SharedL2CacheHierarchy(
    l1i_size=options.l1i_size,
    l1d_size=options.l1d_size,
    l2_size=options.l2_size,
)
memory = SingleChannelDDR3_1600(size="512MiB")

# Connecting the hardware components together
board = SimpleBoard(
    clk_freq="1GHz",
    processor=processor,
    memory=memory,
    cache_hierarchy=cache_hierarchy,
)

# 3. Load the local executable and pass its arguments unchanged.
binary = BinaryResource(local_path=str(options.binary.resolve()))
board.set_se_binary_workload(binary=binary, arguments=options.args)

# 4. Run until the program exits.
simulator = Simulator(board=board)
simulator.run()
