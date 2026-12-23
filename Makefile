# One Makefile for every block. Run it from the repository root.
#   make sim BLOCK=alu                              build and run tb_alu
#   make sim BLOCK=fifo TEST=fifo_full_test SEED=7  one UVM test, one seed
#   make run BLOCK=fifo TEST=... SEED=8             run again without building
#   make waves BLOCK=alu      run with +waves and open the viewer
#   make lint BLOCK=alu       RTL only
#   make syn BLOCK=alu        RTL only, sv2v + Yosys: cell count and latch check
#   make regress [J=4]        everything in regress.list
#   make new-unit NAME=foo    make new-uvm NAME=foo    empty shells for a new block or environment
#   make asm P=sw/bare/sort.c ISA=rv64im               program -> .elf .hex .spike.log in build/sw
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
ISA   ?= rv64im
TOP   ?= tb_$(BLOCK)
LIST  ?= flists/tb_$(BLOCK).f
 
D     := build/$(SIM)/$(BLOCK)
RUN   := $(D)/$(if $(TEST),$(TEST),run)_$(SEED)
UVM   := $(shell grep -qs '^// uvm' $(LIST) && echo 1)
PARGS := $(if $(TEST),+UVM_TESTNAME=$(TEST)) $(PLUS)
 
# ---------------------------------------------------------------- one block per simulator
ifeq ($(SIM),xrun)
  BUILD = xrun -64bit -sv -elaborate -timescale 1ns/1ps -access +rwc -xmlibdirpath $(D) -l $(D)/build.log \
          $(if $(UVM),-uvm) $(addprefix -define ,$(DEFS)) $(if $(filter 1,$(COV)),-coverage all) -f $(LIST) -top $(TOP)
  EXEC  = xrun -64bit -R -xmlibdirpath $(D) -svseed $(SEED) -l $(RUN).log $(if $(filter 1,$(GUI)),-gui) \
          $(if $(filter 1,$(COV)),-coverage all -covworkdir $(D)/cov -covoverwrite -covtest $(notdir $(RUN))) $(PARGS)
  LINTC = xrun -64bit -sv -hal -xmlibdirpath $(D)/lint -l $(D)/lint.log -f flists/$(BLOCK).f
else ifeq ($(SIM),vcs)
  BUILD = vcs -full64 -sverilog -timescale=1ns/1ps -debug_access+all -kdb -Mdir=$(D)/csrc -o $(D)/simv -l $(D)/build.log \
          $(if $(UVM),-ntb_opts uvm-1.2) $(addprefix +define+,$(DEFS)) $(if $(filter 1,$(COV)),-cm line+cond+fsm+branch+tgl+assert -cm_dir $(D)/cov) \
          -f $(LIST) -top $(TOP)
  EXEC  = $(D)/simv +ntb_random_seed=$(SEED) -l $(RUN).log $(if $(filter 1,$(GUI)),-gui) \
          $(if $(filter 1,$(COV)),-cm line+cond+fsm+branch+tgl+assert -cm_dir $(D)/cov -cm_name $(notdir $(RUN))) $(PARGS)
  LINTC = vcs -full64 -sverilog +lint=all -Mdir=$(D)/lintc -o $(D)/lintv -l $(D)/lint.log -f flists/$(BLOCK).f
else ifeq ($(SIM),verilator)
  BUILD = verilator --binary --timing --trace --assert -j $(J) -Wno-fatal -Wno-lint -Wno-style --timescale 1ns/1ps \
          $(if $(UVM),--vpi $(VL_UVM_FLAGS)) $(addprefix +define+,$(DEFS)) --top-module $(TOP) -Mdir $(D)/obj -f $(LIST) > $(D)/build.log 2>&1 \
          || { grep '%Error' $(D)/build.log | head -20; exit 1; }
  EXEC  = $(D)/obj/V$(TOP) +verilator+seed+$(SEED) $(PARGS) > $(RUN).log 2>&1
  LINTC = verilator --lint-only -Wall -Wno-fatal -Wno-UNUSEDSIGNAL -Wno-UNUSEDPARAM -Wno-DECLFILENAME -Wno-MULTITOP -f flists/$(BLOCK).f 2>&1 | tee $(D)/lint.log
else
  $(error SIM must be xrun, vcs or verilator)
endif
 
.PHONY: help sim build run waves lint syn cov regress asm new-unit new-uvm clean need-block
help:
	@sed -n '1,/^# Options/p' Makefile | sed 's/^# \{0,1\}//'
need-block:
	@test -n "$(BLOCK)" || { echo "say which block: make $(MAKECMDGOALS) BLOCK=<name>   (names: $$(ls flists | sed -n 's/^tb_\(.*\)\.f/\1/p' | tr '\n' ' '))"; exit 1; }
	@mkdir -p $(D)
 
sim: build
	@$(MAKE) --no-print-directory run
build: need-block
	@$(BUILD)
run: need-block
	-@$(EXEC) $(if $(filter verilator,$(SIM)),,> /dev/null 2>&1)
	@python3 scripts/check_log.py $(RUN).log
waves: PLUS += +waves
waves: build
	@$(MAKE) --no-print-directory run PLUS="$(PLUS)" || true
	@case $(SIM) in xrun) simvision waves.vcd;; vcs) dve -vpd waves.vcd || verdi -ssf waves.vcd;; *) gtkwave waves.vcd;; esac &
lint: need-block
	$(LINTC)
syn: need-block
	@sv2v -DSYNTHESIS $(addprefix -D,$(DEFS)) $$(python3 scripts/flist.py flists/$(BLOCK).f) > $(D)/$(BLOCK).v
	@yosys -q -l $(D)/syn.log -p "read_verilog $(D)/$(BLOCK).v; synth -flatten -top $(if $(SYNTOP),$(SYNTOP),$(BLOCK))" > /dev/null
	@sed -n '/Number of cells/,/^$$/p' $(D)/syn.log | tee $(D)/syn.cells
	@if grep -q DLATCH $(D)/syn.cells; then echo "LATCH INFERRED: some always_comb does not assign a signal on every path"; exit 1; else echo "no latches"; fi
cov: need-block
	@case $(SIM) in vcs) urg -dir $(D)/cov.vdb -report $(D)/covreport;; xrun) imc -load $(D)/cov/scope/* ;; esac
regress:
	@python3 scripts/regress.py -j $(J) --sim $(SIM) $(if $(BLOCK),-k $(BLOCK))
asm:
	@bash scripts/build_prog.sh $(P) $(ISA)
new-unit:
	@python3 scripts/new.py unit $(NAME)
new-uvm:
	@python3 scripts/new.py uvm $(NAME)
clean:
	rm -rf build xcelium.d csrc simv* waves.* *.log *.key *.history INCA_libs xrun.* cov_work ucli.key novas* verdi* DVEfiles
