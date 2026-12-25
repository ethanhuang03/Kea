# One Makefile for every block. Run it from the repository root.
#   make sim BLOCK=alu                              build and run tb_alu
#   make sim BLOCK=fifo TEST=fifo_full_test SEED=7  one UVM test, one seed
#   make run BLOCK=fifo TEST=... SEED=8             run again without building
#   make waves BLOCK=alu      run with +waves and open the viewer
#   make lint BLOCK=alu       RTL only
#   make syn BLOCK=alu        RTL only, sv2v + Yosys: cell count and latch check
#   make regress [J=4]        everything in regress.list
#   make progs BLOCK=core SUITE=user,bare           programs on the core, each compared with Spike
#   make sim BLOCK=core PROG=bare-sort              one program that make progs has built (build/sw/<name>)
#   make rules                Lab 4.1: every rule of the AXI checker, broken once
#   make vectors              expected values for tb_decoder
#   make linux                boot ROM, Linux and OpenSBI into build/linux
#   make soc-io               Lab 5.6: a program that uses SPI and GPIO, on the whole SoC
#   make todo [PHASE=3]       how many TODOs are left in each file
# BLOCK is the part of a file list's name after tb_:  flists/tb_<BLOCK>.f
# Options: SIM=xrun|vcs|verilator  PLUS="+n=1000"  DEFS="A B=1"  COV=1  GUI=1
SIM   ?= xrun
BLOCK ?=
TEST  ?=
SEED  ?= 1
PLUS  ?=
DEFS  ?=
COV   ?= 0
GUI   ?= 0
J     ?= 4
SUITE ?= user,bare
PROG  ?=
PHASE ?=
TOP   ?= tb_$(BLOCK)
LIST  ?= flists/tb_$(BLOCK).f
SF    ?= ../berkeley-softfloat-3

D     := build/$(SIM)/$(BLOCK)
RUN   := $(D)/$(if $(TEST),$(TEST),run)_$(SEED)
UVM   := $(shell grep -qs '^// uvm' $(LIST) && echo 1)
PARGS := $(if $(TEST),+UVM_TESTNAME=$(TEST)) $(if $(PROG),$(shell cat build/sw/$(PROG).args)) $(PLUS)

# tb_fpu calls Berkeley SoftFloat through DPI
ifeq ($(BLOCK),fpu)
  SFI := $(abspath $(SF))/source/include
  SFL := $(abspath $(SF))/build/Linux-x86_64-GCC/softfloat.a
  DPI_xrun      := units/fpu/tb/fpu_ref.cpp -Wcxx,-I$(SFI) -Wld,$(SFL)
  DPI_vcs       := units/fpu/tb/fpu_ref.cpp $(SFL) -CFLAGS "-I$(SFI)"
  DPI_verilator := units/fpu/tb/fpu_ref.cpp -CFLAGS -I$(SFI) -LDFLAGS $(SFL)
endif
DPI   = $(DPI_$(SIM))

# ---------------------------------------------------------------- one block per simulator
ifeq ($(SIM),xrun)
  BUILD = xrun -64bit -sv -elaborate -timescale 1ns/1ps -access +rwc -xmlibdirpath $(D) -l $(D)/build.log \
          $(if $(UVM),-uvm) $(addprefix -define ,$(DEFS)) $(if $(filter 1,$(COV)),-coverage all) -f $(D)/files.f $(DPI) -top $(TOP)
  EXEC  = xrun -64bit -R -xmlibdirpath $(D) -svseed $(SEED) -l $(RUN).log $(if $(filter 1,$(GUI)),-gui) \
          $(if $(filter 1,$(COV)),-coverage all -covworkdir $(D)/cov -covoverwrite -covtest $(notdir $(RUN))) $(PARGS)
  LINTC = xrun -64bit -sv -hal -xmlibdirpath $(D)/lint -l $(D)/lint.log -f $(D)/rtl.f
else ifeq ($(SIM),vcs)
  BUILD = vcs -full64 -sverilog -timescale=1ns/1ps -debug_access+all -kdb -Mdir=$(D)/csrc -o $(D)/simv -l $(D)/build.log \
          $(if $(UVM),-ntb_opts uvm-1.2) $(addprefix +define+,$(DEFS)) $(if $(filter 1,$(COV)),-cm line+cond+fsm+branch+tgl+assert -cm_dir $(D)/cov) \
          -f $(D)/files.f $(DPI) -top $(TOP)
  EXEC  = $(D)/simv +ntb_random_seed=$(SEED) -l $(RUN).log $(if $(filter 1,$(GUI)),-gui) \
          $(if $(filter 1,$(COV)),-cm line+cond+fsm+branch+tgl+assert -cm_dir $(D)/cov -cm_name $(notdir $(RUN))) $(PARGS)
  LINTC = vcs -full64 -sverilog +lint=all -Mdir=$(D)/lintc -o $(D)/lintv -l $(D)/lint.log -f $(D)/rtl.f
else ifeq ($(SIM),verilator)
  BUILD = verilator --binary --timing --trace --assert -j $(J) -Wno-fatal -Wno-lint -Wno-style --timescale 1ns/1ps \
          $(if $(UVM),--vpi $(VL_UVM_FLAGS)) $(VL_FLAGS) $(addprefix +define+,$(DEFS)) $(DPI) --top-module $(TOP) -Mdir $(D)/obj \
          -f $(D)/files.f > $(D)/build.log 2>&1 || { grep '%Error' $(D)/build.log | head -20; exit 1; }
  EXEC  = $(D)/obj/V$(TOP) +verilator+seed+$(SEED) +verilator+error+limit+1000 $(PARGS) > $(RUN).log 2>&1
  LINTC = verilator --lint-only -Wall -Wno-fatal -Wno-UNUSEDSIGNAL -Wno-UNUSEDPARAM -Wno-DECLFILENAME -Wno-MULTITOP -f $(D)/rtl.f 2>&1 | tee $(D)/lint.log
else
  $(error SIM must be xrun, vcs or verilator)
endif

.PHONY: help sim build run waves lint syn cov regress rules progs vectors linux soc-io todo clean need-block
help:
	@sed -n '1,/^# Options/p' Makefile | sed 's/^# \{0,1\}//'
need-block:
	@test -n "$(BLOCK)" || { echo "say which block: make $(MAKECMDGOALS) BLOCK=<name>   (names: $$(ls flists | sed -n 's/^tb_\(.*\)\.f/\1/p' | tr '\n' ' '))"; exit 1; }
	@mkdir -p $(D)

sim: build
	@$(MAKE) --no-print-directory run
build: need-block
	@python3 scripts/flist.py $(LIST) > $(D)/files.f
	@$(BUILD)
run: need-block
	-@$(EXEC) $(if $(filter verilator,$(SIM)),,> /dev/null 2>&1)
	@python3 scripts/check_log.py $(RUN).log
waves: PLUS += +waves
waves: build
	@$(MAKE) --no-print-directory run PLUS="$(PLUS)" || true
	@case $(SIM) in xrun) simvision waves.vcd;; vcs) dve -vpd waves.vcd || verdi -ssf waves.vcd;; *) gtkwave waves.vcd;; esac &
lint: need-block
	@python3 scripts/flist.py flists/common.f $(wildcard flists/$(BLOCK).f) > $(D)/rtl.f
	$(LINTC)
syn: need-block
	@sv2v -DSYNTHESIS $(addprefix -D,$(DEFS)) $$(python3 scripts/flist.py flists/common.f $(wildcard flists/$(BLOCK).f)) > $(D)/$(BLOCK).v
	@yosys -q -l $(D)/syn.log -p "read_verilog $(D)/$(BLOCK).v; synth -flatten -top $(if $(SYNTOP),$(SYNTOP),$(BLOCK))" > /dev/null
	@sed -n '/Number of cells/,/^$$/p' $(D)/syn.log | tee $(D)/syn.cells
	@if grep -q DLATCH $(D)/syn.cells; then echo "LATCH INFERRED: some always_comb does not assign a signal on every path"; exit 1; else echo "no latches"; fi
cov: need-block
	@case $(SIM) in vcs) urg -dir $(D)/cov.vdb -report $(D)/covreport;; xrun) imc -load $(D)/cov/scope/* ;; esac
regress:
	@python3 scripts/regress.py -j $(J) --sim $(SIM) $(if $(BLOCK),-k $(BLOCK))
rules:
	@$(MAKE) --no-print-directory build BLOCK=axi_checker
	@python3 scripts/check_rules.py $(SIM)
progs: build
	@python3 scripts/progs.py $(BLOCK) -s $(SUITE) -j $(J) --sim $(SIM) $(if $(PLUS),--plus="$(PLUS)")
vectors:
	@mkdir -p build
	@python3 units/decoder/tb/gen_vectors.py > build/dec_i.vec
	@python3 units/decoder/tb/gen_vectors.py --fp > build/dec_f.vec
	@wc -l build/dec_i.vec build/dec_f.vec
linux:
	@bash scripts/build_linux.sh
build/linux/boot_rom.hex:
	@mkdir -p build/linux && bash sw/boot/build_rom.sh $(CURDIR)/build/linux
soc-io: build/linux/boot_rom.hex
	@mkdir -p build/sw
	@riscv64-unknown-elf-gcc -O2 -march=rv64ima_zicsr_zifencei -mabi=lp64 -static -nostdlib -nostartfiles -ffreestanding -mcmodel=medany \
	  -T sw/bare/link.ld sw/bare/crt0.S sw/bare/spi_gpio.c -o build/sw/spi_gpio.elf
	@riscv64-unknown-elf-objcopy -O verilog --change-addresses -0x80000000 build/sw/spi_gpio.elf build/sw/spi_gpio.hex
	@$(MAKE) --no-print-directory sim BLOCK=soc DEFS="SPI $(DEFS)" PLUS='+img=build/sw/spi_gpio.hex "+expect=KEA: SPI and GPIO work" +max_cycles=400000'
todo:
	@python3 scripts/todo.py $(PHASE)
clean:
	rm -rf build xcelium.d csrc simv* waves.* *.log *.key *.history INCA_libs xrun.* cov_work ucli.key novas* verdi* DVEfiles
