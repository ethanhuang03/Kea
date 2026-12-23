#!/usr/bin/env python3
"""Empty shells, so that a new block starts with the interesting part.
  python3 scripts/new.py unit <name>   units/<name>/{req.md,rtl,tb}, a plain bench and both file lists
  python3 scripts/new.py uvm  <name>   a UVM environment for that unit: <name>_if, <name>_tb_pkg, tb_<name>_uvm
Existing files are never overwritten. The UVM shell compiles and runs, and fails, until you fill it in."""
import os, re, sys
 
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
 
REQ = """# Requirements: {n}
 
Spec: {spec}. Bench: {bench}.
 
One behaviour per row, visible at the ports, and it must be able to fail. No empty cell in the last column.
 
| ID | Requirement | From | Checked by |
| --- | --- | --- | --- |
| {tag}-1 |  |  |  |
"""
 
TB = """// Bench for {n}. TODO: declare the DUT's signals, drive them, compare with a model.
module tb_{n};
  logic clk = 0, rst_n = 0;
  always #5 clk = ~clk;
  initial begin repeat (3) @(posedge clk); rst_n <= 1; end
 
  int errors = 0, checks = 0;
  task automatic check(string what, logic [63:0] got, logic [63:0] exp);
    checks++;
    if (got !== exp) begin
      errors++;
      if (errors < 20) $display("[%0t] ERROR %s: got %h, expected %h", $time, what, got, exp);
    end
  endtask
 
  // TODO: {dut} dut (.*);
 
  initial begin
    wait (rst_n);
    // TODO: stimulus
    $display("tb_{n}: %0d checks, %0d errors", checks, errors);
    if (errors == 0 && checks > 0) $display("TEST PASSED"); else $display("TEST FAILED");
    $finish;
  end
 
  initial if ($test$plusargs("waves")) begin $dumpfile("waves.vcd"); $dumpvars(0, tb_{n}); end
  initial begin #10ms; $display("ERROR timeout"); $finish; end
endmodule
"""
 
UVM_IF = """interface {n}_if (input logic clk, input logic rst_n);
  // TODO: the DUT's pins
endinterface
"""
 
UVM_PKG = """package {n}_tb_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"
 
  class {n}_item extends uvm_sequence_item;
    `uvm_object_utils({n}_item)
    // TODO: rand fields and constraints
    function new(string name = "{n}_item"); super.new(name); endfunction
    // TODO: convert2string, and do_compare if a scoreboard compares items
  endclass
 
  class {n}_driver extends uvm_driver #({n}_item);
    `uvm_component_utils({n}_driver)
    virtual {n}_if vif;
    function new(string name, uvm_component parent); super.new(name, parent); endfunction
    task run_phase(uvm_phase phase);
      forever begin
        seq_item_port.get_next_item(req);
        // TODO: drive req
        @(posedge vif.clk);
        seq_item_port.item_done();
      end
    endtask
  endclass
 
  class {n}_monitor extends uvm_monitor;
    `uvm_component_utils({n}_monitor)
    virtual {n}_if vif;
    uvm_analysis_port #({n}_item) ap;
    function new(string name, uvm_component parent); super.new(name, parent); ap = new("ap", this); endfunction
    task run_phase(uvm_phase phase);
      // TODO: rebuild items from the pins and ap.write() each one
    endtask
  endclass
 
  class {n}_agent extends uvm_agent;
    `uvm_component_utils({n}_agent)
    {n}_driver drv; {n}_monitor mon; uvm_sequencer #({n}_item) sqr;
    function new(string name, uvm_component parent); super.new(name, parent); endfunction
    function void build_phase(uvm_phase phase);
      virtual {n}_if vif;
      super.build_phase(phase);                 // reads is_active from the config database
      if (!uvm_config_db#(virtual {n}_if)::get(this, "", "vif", vif)) `uvm_fatal("CFG", "no vif")
      mon = {n}_monitor::type_id::create("mon", this); mon.vif = vif;
      if (get_is_active() == UVM_ACTIVE) begin
        drv = {n}_driver::type_id::create("drv", this); drv.vif = vif;
        sqr = uvm_sequencer#({n}_item)::type_id::create("sqr", this);
      end
    endfunction
    function void connect_phase(uvm_phase phase);
      if (get_is_active() == UVM_ACTIVE) drv.seq_item_port.connect(sqr.seq_item_export);
    endfunction
  endclass
 
  class {n}_sb extends uvm_subscriber #({n}_item);
    `uvm_component_utils({n}_sb)
    int unsigned n_checked;
    function new(string name, uvm_component parent); super.new(name, parent); endfunction
    function void write({n}_item t);
      // TODO: compare with the model, count n_checked
    endfunction
    function void check_phase(uvm_phase phase);
      if (n_checked == 0) `uvm_error("SB", "nothing was checked")
    endfunction
  endclass
 
  // TODO: coverage subscriber
 
  class {n}_env extends uvm_env;
    `uvm_component_utils({n}_env)
    {n}_agent agent; {n}_sb sb;
    function new(string name, uvm_component parent); super.new(name, parent); endfunction
    function void build_phase(uvm_phase phase);
      agent = {n}_agent::type_id::create("agent", this);
      sb    = {n}_sb::type_id::create("sb", this);
    endfunction
    function void connect_phase(uvm_phase phase); agent.mon.ap.connect(sb.analysis_export); endfunction
  endclass
 
  class {n}_seq extends uvm_sequence #({n}_item);
    `uvm_object_utils({n}_seq)
    int unsigned n = 20;
    function new(string name = "{n}_seq"); super.new(name); endfunction
    task body();
      void'($value$plusargs("n=%d", n));
      repeat (n) begin
        req = {n}_item::type_id::create("req");
        start_item(req);
        if (!req.randomize()) `uvm_fatal("RAND", "randomize failed")
        finish_item(req);
      end
    endtask
  endclass
 
  class {n}_base_test extends uvm_test;
    `uvm_component_utils({n}_base_test)
    {n}_env env;
    function new(string name, uvm_component parent); super.new(name, parent); endfunction
    function void build_phase(uvm_phase phase); env = {n}_env::type_id::create("env", this); endfunction
    function void end_of_elaboration_phase(uvm_phase phase); uvm_root::get().set_timeout(10ms, 0); endfunction
    task run_phase(uvm_phase phase);
      {n}_seq seq = {n}_seq::type_id::create("seq");
      phase.raise_objection(this);
      wait (env.agent.mon.vif.rst_n === 1'b1);
      seq.start(env.agent.sqr);
      phase.drop_objection(this);
    endtask
    function void report_phase(uvm_phase phase);
      uvm_report_server rs = uvm_report_server::get_server();
      if (rs.get_severity_count(UVM_ERROR) + rs.get_severity_count(UVM_FATAL) == 0) `uvm_info("TEST", "TEST PASSED", UVM_NONE)
      else `uvm_info("TEST", "TEST FAILED", UVM_NONE)
    endfunction
  endclass
  // TODO: one test per row of the lab's table, extending {n}_base_test
endpackage
"""
 
UVM_TOP = """module tb_{n}_uvm;
  import uvm_pkg::*;
  import {n}_tb_pkg::*;
  logic clk = 0, rst_n = 0;
  always #5 clk = ~clk;
  initial begin repeat (3) @(posedge clk); rst_n <= 1; end
 
  {n}_if vif (clk, rst_n);
  // TODO: {dut} dut (...);
 
  initial begin
    uvm_config_db#(virtual {n}_if)::set(null, "uvm_test_top.env.agent", "vif", vif);
    run_test();
  end
  initial if ($test$plusargs("waves")) begin $dumpfile("waves.vcd"); $dumpvars(0, tb_{n}_uvm); end
endmodule
"""
 
 
def put(path, text):
    p = os.path.join(ROOT, path)
    if os.path.exists(p):
        print(f"kept     {path}")
        return
    os.makedirs(os.path.dirname(p), exist_ok=True)
    open(p, "w").write(text)
    print(f"created  {path}")
 
 
def fill(t, **k):
    for a, b in k.items():
        t = t.replace("{" + a + "}", b)
    return t
 
 
def unit(n, base=None, spec="TODO", dut=None, tb=True, tag=None):
    base = base or f"units/{n}"
    os.makedirs(os.path.join(ROOT, base, "rtl"), exist_ok=True)
    put(f"{base}/req.md", fill(REQ, n=os.path.basename(base), spec=spec, bench=f"tb_{n}", tag=tag or re.sub(r"[^A-Z]", "", n.upper())[:3]))
    if tb:
        put(f"{base}/tb/tb_{n}.sv", fill(TB, n=n, dut=dut or n))
 
 
def uvm(n, base=None):
    base = base or next((b for b in (f"units/{n}", f"integration/{n}") if os.path.isdir(os.path.join(ROOT, b))), f"units/{n}")
    put(f"{base}/tb/{n}_if.sv", fill(UVM_IF, n=n))
    put(f"{base}/tb/{n}_tb_pkg.sv", fill(UVM_PKG, n=n))
    put(f"{base}/tb/tb_{n}_uvm.sv", fill(UVM_TOP, n=n, dut=n))
    put(f"flists/tb_{n}_uvm.f", f"// uvm\n-f flists/common.f\n-f flists/{n}.f\n{base}/tb/{n}_if.sv\n{base}/tb/{n}_tb_pkg.sv\n{base}/tb/tb_{n}_uvm.sv\n")
    print(f"run it:  make sim BLOCK={n}_uvm TEST={n}_base_test")
 
 
if __name__ == "__main__":
    if len(sys.argv) != 3 or sys.argv[1] not in ("unit", "uvm") or not re.fullmatch(r"[a-z]\w*", sys.argv[2]):
        sys.exit(__doc__)
    if sys.argv[1] == "uvm":
        uvm(sys.argv[2])
    else:
        n = sys.argv[2]
        unit(n)
        put(f"flists/{n}.f", f"units/{n}/rtl/{n}.sv\n")
        put(f"flists/tb_{n}.f", f"-f flists/common.f\n-f flists/{n}.f\nunits/{n}/tb/tb_{n}.sv\n")
