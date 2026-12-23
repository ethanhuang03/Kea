# Kea

**Kea Executes Ahead**: a 2-wide out-of-order RISC-V CPU, written by hand in SystemVerilog and verified with UVM.

Work in progress. The targets below are what the design is built toward, not what it does today.

## Targets

- RV64IMAC with M, S and U modes, Sv39 virtual memory, enough to boot Linux
- 2-wide fetch, rename, dispatch and commit; register renaming onto a physical register file, issue queues, a reorder buffer and a load/store unit
- Instruction and data caches on an AXI4 crossbar
- SoC peripherals on AXI4-Lite: CLINT, PLIC, 16550 UART, SPI, GPIO, boot ROM
- Physical design on sky130 with LibreLane, through to a GDS that passes signoff checks
- Later: F/D floating point and performance work

## Layout

```
common/       shared packages and building blocks (FIFOs, arbiters, SRAM wrappers)
units/<blk>/  one functional block each: req.md, rtl/, tb/
integration/  blocks put together: io_core, core, cpu, soc
verif/        reusable UVM agents (valid-ready, AXI4, AXI4-Lite, UART)
flists/       file lists, <blk>.f for RTL and tb_<blk>.f for its bench
sw/           bare-metal programs, test environment, Linux boot files
pd/           synthesis, place-and-route and timing
scripts/      regression, program build and helper scripts
```

Every block starts from its `req.md`: numbered requirements written from the spec, each one tied to the check or coverage point that proves it.

## Running

```
make help                                   all targets and options
make sim BLOCK=alu                          build and run one bench
make sim BLOCK=rob TEST=rob_rand_test SEED=7
make lint BLOCK=alu
make syn BLOCK=alu                          sv2v + Yosys cell count and latch check
make regress J=4                            everything in regress.list
make asm P=sw/bare/prog.c ISA=rv64im        program to .elf, .hex and a Spike trace
```

`SIM=xrun|vcs|verilator` picks the simulator. `bash scripts/check_tools.sh` lists what else is installed: a RISC-V GCC toolchain, Spike, sv2v, Yosys, and later dtc, OpenSTA and OpenROAD.

## Verification

Each block has its own bench, using UVM where the interface and state space call for it (ROB, AXI crossbar, peripherals, full CPU) and a lighter SystemVerilog bench elsewhere. At core level, programs run against Spike and the retired-instruction traces are compared one by one. `regress.list` grows by one line each time a bench passes for the first time, and lines are never removed.
