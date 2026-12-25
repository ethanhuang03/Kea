// UVM environment for the crossbar: two master agents, two slave agents, a scoreboard that pairs what a master
// saw with what a slave saw, coverage, and virtual sequences that keep both masters busy at the same time.
package xbar_tb_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"
  import axi_agent_pkg::*;

  localparam int NM = 2, NS = 2;
  localparam logic [15:0] PAGE [NS] = '{16'h8000, 16'h1000};     // addr[31:16] of each slave
  localparam logic [15:0] NOBODY = 16'h4000;

  // TODO 1: function slave_of(address): 0 or 1 by the upper 16 bits (PAGE), -1 if no slave owns it.

  // ------------------------------------------------------------------ sequences
  class xbar_seq extends axi_rand_seq;
    `uvm_object_utils(xbar_seq)
    function new(string name = "xbar_seq"); super.new(name); endfunction

    // TODO 2: target: a slave number, or -1 for anywhere. rand_item: randomize with the address in that
    //   slave's page; for -1: 45% each slave and 10% NOBODY.
  endclass

  class xbar_base_vseq extends uvm_sequence;
    `uvm_object_utils(xbar_base_vseq)

    // TODO 3: The handles of the two real sequencers, and n = 500. A virtual sequence has no items of its
    //   own.

    function new(string name = "xbar_base_vseq"); super.new(name); endfunction
  endclass

  class xbar_rand_vseq extends xbar_base_vseq;          // both masters, everywhere
    `uvm_object_utils(xbar_rand_vseq)
    function new(string name = "xbar_rand_vseq"); super.new(name); endfunction

    // TODO 4: body: start one xbar_seq on each master's sequencer, both at the same time, and wait for both.
    //   Syntax: foreach (sqr[m]) begin automatic int k = m; fork ... join_none end   wait fork;
  endclass

  class xbar_hot_vseq extends xbar_base_vseq;           // phases: both on one slave, then crossed over
    `uvm_object_utils(xbar_hot_vseq)
    function new(string name = "xbar_hot_vseq"); super.new(name); endfunction

    // TODO 5: body in four phases with n/4 items each: both on slave 0, both on slave 1, then crossed (each
    //   its own slave, and swapped).
  endclass

  // ------------------------------------------------------------------ scoreboard
  // No memory model: the interconnect is correct if every transaction leaves by the right port,
  // unchanged, and nothing extra appears. The two sides may report in any order.
  `uvm_analysis_imp_decl(_m)
  `uvm_analysis_imp_decl(_s)
  class xbar_sb extends uvm_scoreboard;
    `uvm_component_utils(xbar_sb)
    function new(string name, uvm_component parent); super.new(name, parent); endfunction

    // TODO 6: The scoreboard: two analysis imps (the macros above make write_m and write_s), queues from_m
    //   and from_s per slave, two counters. The constructor creates both imps.

    // TODO 7: function take(queue, item): find an equal item, delete it, return 1; else 0.
    //   Syntax: function bit take(ref axi_txn q [$], input axi_txn t);

    // TODO 8: write_m: an address that nobody owns must come back with DECERR and the right number of beats.
    //   Else pair it with the slave's queue, or wait in from_m.

    // TODO 9: write_s: did it arrive at the right slave? Then pair it, or wait in from_s.

    // TODO 10: check_phase: whatever is left over was lost (from_m) or invented (from_s). Zero pairs is an
    //   error too.
  endclass

  // ------------------------------------------------------------------ coverage
  class xbar_cov extends uvm_subscriber #(axi_txn);
    `uvm_component_utils(xbar_cov)

    // TODO 11: The covergroup over the last transaction: master, destination (0, 1, none), direction, burst,
    //   length bins, response, the cross master x destination x direction, and burst x length x direction
    //   without the impossible WRAP of one beat. Then the constructor.
    function new(string name, uvm_component parent); super.new(name, parent); /* create cg here */ endfunction

    function void write(axi_txn t);

      // TODO 12: Set the sampled variables, then cg.sample().
    endfunction

    // TODO 13: report_phase: print the coverage.
  endclass

  // ------------------------------------------------------------------ env
  class xbar_env extends uvm_env;
    `uvm_component_utils(xbar_env)

    // TODO 14: Handles: arrays of agents and configurations, scoreboard, coverage.

    function new(string name, uvm_component parent); super.new(name, parent); endfunction

    // TODO 15: build_phase: per agent create its cfg, get its interface ("m0", "m1", "s0", "s1"), set src,
    //   publish the cfg for the agent's path, create the agent. Slaves also get a memory each; the last 4 KB
    //   of each page answer SLVERR. max_rd from +max_rd.

    // TODO 16: connect_phase: masters to the scoreboard and to coverage, slaves to the scoreboard.
  endclass

  // ------------------------------------------------------------------ tests
  class xbar_base_test extends uvm_test;
    `uvm_component_utils(xbar_base_test)

    // TODO 17: env and n = 1000.

    function new(string name, uvm_component parent); super.new(name, parent); endfunction

    // TODO 18: build_phase: n from +n, create env.

    // TODO 19: run_phase: create a xbar_base_vseq with the factory (the tests below override its type), hand
    //   it both sequencers, start it on null.

    // TODO 20: report_phase: counts, and TEST PASSED if no error.
  endclass

  class xbar_rand_test extends xbar_base_test;
    `uvm_component_utils(xbar_rand_test)
    function new(string name, uvm_component parent); super.new(name, parent); endfunction

    // TODO 21: build_phase: override xbar_base_vseq by xbar_rand_vseq, then call super.build_phase.
  endclass

  class xbar_hot_test extends xbar_base_test;
    `uvm_component_utils(xbar_hot_test)
    function new(string name, uvm_component parent); super.new(name, parent); endfunction

    // TODO 22: The same with xbar_hot_vseq.
  endclass

  class xbar_slow_test extends xbar_rand_test;          // same traffic, unwilling slaves and masters
    `uvm_component_utils(xbar_slow_test)
    function new(string name, uvm_component parent); super.new(name, parent); endfunction

    // TODO 23: The same traffic with slow partners: change the knobs in env.sc and env.mc after everything
    //   is built.
  endclass
endpackage
