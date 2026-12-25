# Kea

**Kea Executes Ahead**: a 2-wide out-of-order RV64 CPU and SoC, designed in SystemVerilog and verified with UVM, all written by hand.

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

## Layout

```
common/       shared packages and building blocks (FIFOs, arbiters, SRAM wrappers)
units/<blk>/  one functional block each, with rtl/ and tb/
integration/  blocks put together: core, cpu (core + caches + AXI), soc
verif/        reusable UVM agents (valid-ready, AXI4, AXI4-Lite, UART) and Spike co-simulation
flists/       file lists: <blk>.f for RTL, tb_<blk>.f for its bench
sw/           bare-metal programs, test environment, boot ROM, CoreMark port, Linux files
scripts/      regression, program build and Linux build
```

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
