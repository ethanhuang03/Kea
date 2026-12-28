# Kea

**Kea Executes Ahead**: a 2-wide out-of-order RV64 CPU and SoC, designed in SystemVerilog and verified with UVM, all written by hand. Documentation and boilerplate code by Claude.

Work in progress. The list below is what the design is built toward, not what it does today.

## Targets

- **ISA:** RV64IMA with Zicsr and Zifencei first, then F and D, then C, ending at RV64GC. M, S and U modes, Sv39 virtual memory, enough to boot OpenSBI and Linux.
- **Core:** 2-wide fetch, decode, rename, dispatch and commit. Register renaming onto a physical register file, issue queues with back-to-back wakeup, a 32-entry reorder buffer with precise exceptions, and a load/store unit with store-to-load forwarding.
- **Front end:** BTB, bimodal predictor and return address stack, later gshare.
- **Floating point:** an FPU with its own register class running through the whole core, checked against Berkeley SoftFloat.
- **Performance:** hardware counters, recovery from mispredictions at execute instead of at commit, a non-blocking data cache, compressed instructions, and CoreMark to measure the results.
- **Memory system:** 16 KB 4-way instruction and data caches with TLBs and a page-table walker, on an AXI4 crossbar.
- **SoC:** CLINT, PLIC, 16550 UART, SPI, GPIO and a boot ROM on AXI4-Lite.
- **Later, optional:** synthesis and place-and-route on sky130.

## Repository layout

```
kea/
├── Makefile          one Makefile for every block; run from the repo root (make help)
├── regress.list      tests run by make regress, grouped by phase
├── common/           shared code used by many blocks
├── units/            one directory per functional block
├── integration/      blocks put together: core → cpu → soc
├── verif/            reusable UVM agents and Spike co-simulation
├── flists/           file lists that say what each build compiles
├── sw/               software that runs on Kea
└── scripts/          Python and shell helpers called by the Makefile
```

Every block follows the same pattern: RTL in `rtl/`, its bench in `tb/`, and a pair of file lists, `flists/<blk>.f` (RTL only) and `flists/tb_<blk>.f` (RTL plus bench). The `BLOCK=` name given to `make` is the part of the file list name after `tb_`.

### `common/`

| Path | Contents |
|------|----------|
| `common/rtl/*_pkg.sv` | Shared types and parameters: `cpu_pkg`, `ooo_pkg` (ROB, rename and issue sizes), `axi_pkg`, `mmu_pkg`, `fpu_pkg` |
| `common/rtl/` | Building blocks: `fifo`, `skid_buffer`, `pipe_reg`, `rr_arbiter`, `plru4`, `sat_counter`, `ffs`, `sram_1rw` |
| `common/tb/` | Benches for the building blocks: `tb_fifo` (UVM), `tb_sat_ffs`, `tb_l2` (pipe_reg, rr_arbiter, uart_tx) |

### `units/`

| Block | RTL | Role |
|-------|-----|------|
| `frontend` | `frontend.sv`, `frontend_c.sv` | Fetch, BTB, branch predictor, return address stack; `_c` adds compressed fetch |
| `decoder` | `ooo_decoder.sv`, `rvc_expand.sv` | 2-wide decode; RVC to 32-bit expansion |
| `imm_gen` | `imm_gen.sv` | Immediate extraction |
| `rename` | `rename.sv` | Register alias table and free list |
| `prf` | `prf.sv` | Physical register file |
| `issue_queue` | `issue_queue.sv`, `issue_queue_am.sv` | Integer issue queue; age-matrix queue for floating point |
| `rob` | `rob.sv` | 32-entry reorder buffer, precise exceptions |
| `alu` | `alu.sv` | Integer ALU |
| `branch_unit` | `branch_unit.sv` | Branch resolution and redirect |
| `muldiv` | `muldiv.sv` | M-extension multiply and divide |
| `fpu` | `fpu.sv`, `fp_round.sv` | F/D floating point (bench checks against SoftFloat via DPI) |
| `csr` | `csr_unit.sv` | CSRs, privilege modes, traps |
| `lsu` | `lsu.sv` | Load/store unit, store-to-load forwarding |
| `mmu` | `tlb.sv`, `ptw.sv`, `immu.sv` | Sv39 TLBs and page-table walker |
| `icache` | `icache.sv` | Instruction cache |
| `dcache` | `dcache.sv`, `dcache_nb.sv` | Data cache, blocking and non-blocking |
| `axi_xbar` | `axi_xbar.sv` | AXI4 crossbar |
| `axil_fabric` | `axi2axil.sv`, `axil_demux.sv` | AXI4 to AXI4-Lite bridge and peripheral demux |
| `periph` | `clint`, `plic`, `uart16550`, `uart_tx`, `tiny_spi`, `gpio`, `boot_rom` | SoC peripherals |

### `integration/`

| Level | Top | Contents |
|-------|-----|----------|
| `core/` | `kea_core.sv` | Out-of-order pipeline, frontend to commit |
| `cpu/` | `kea_cpu.sv` | Core plus caches, MMU and AXI; plain and UVM benches with a retire interface for Spike comparison |
| `soc/` | `kea_soc.sv` | CPU plus interconnect and peripherals; boots OpenSBI and Linux |

### `verif/`

| Path | Contents |
|------|----------|
| `vr_agent/` | Generic valid/ready UVM agent |
| `axi_agent/` | AXI4 agent, protocol checker (`axi_checker.sv`), memory model, tap; `tb/` breaks each checker rule on purpose |
| `axil_agent/` | AXI4-Lite agent |
| `uart_agent/` | UART agent for reading console output |
| `cosim/` | `rand_prog.py` (random program generator), `trace_compare.py` (retire trace vs. Spike) |

### `sw/`

| Path | Contents |
|------|----------|
| `bare/` | Bare-metal tests: startup (`crt0.S`, `link.ld`), sort, kernels, pointer chase, stream, fence.i, interrupts, perf counters, SPI/GPIO |
| `env/kea/` | riscv-tests environment for Kea |
| `include/` | Minimal `stdio.h`, `string.h`, `ctype.h` |
| `boot/` | Boot ROM source, device tree (`kea.dts`), ROM build script |
| `coremark/` | CoreMark port |
| `linux/` | Kernel config, initramfs and init programs |

### `scripts/`

| Script | Purpose |
|--------|---------|
| `flist.py` | Expands nested file lists for a build |
| `check_log.py` | Decides pass/fail from a simulation log |
| `regress.py` | Runs `regress.list` in parallel |
| `progs.py` | Builds programs and compares each run with Spike |
| `check_rules.py` | Runs every AXI checker rule test (`make rules`) |
| `check_rvc.py` | Checks every 16-bit encoding from `rvc_expand` against binutils |
| `build_linux.sh`, `get_sources.sh` | Fetch and build OpenSBI and Linux |
| `check_tools.sh` | Lists the tools that are missing |
| `todo.py`, `phases.txt` | Counts TODOs left per file and per phase (`make todo`) |

Build output goes to `build/` (per simulator and block, e.g. `build/xrun/alu/`), which git ignores.

## Verification

- **Leaf blocks and single-interface units** get plain SystemVerilog benches with constrained-random stimulus, a reference model and SVA.
- **Blocks with several interfaces or protocols** get full UVM environments: FIFO, ROB, D-cache, AXI crossbar, peripherals (with a register model) and the whole CPU. These use agents, sequences, scoreboards and functional coverage.
- **AXI** is checked by protocol assertions in the UVM agent, and every rule is broken once on purpose to prove the checker catches it.
- **The core** runs in lockstep with Spike on riscv-tests, directed programs and random programs, compared one retired instruction at a time.
- **The SoC** is checked by booting OpenSBI and Linux and checking the UART output.

## Running

```
make help                                          all targets and options
make sim BLOCK=alu                                 build and run one bench
make sim BLOCK=rob_uvm TEST=rob_rand_test SEED=7   one UVM test, one seed
make regress J=4                                   everything in regress.list
make progs BLOCK=core SUITE=user,bare              programs on the core, each compared with Spike
make linux                                         build the boot ROM, OpenSBI and Linux
make lint BLOCK=alu     make syn BLOCK=alu         lint, and a Yosys latch and cell check
```

`SIM=xrun|vcs|verilator` picks the simulator; UVM needs Xcelium or VCS. `bash scripts/check_tools.sh` lists what else is needed: a RISC-V GCC toolchain, Spike, dtc, and sv2v and Yosys for the synthesis check.
