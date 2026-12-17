`timescale 1ns/1ps
`include "uvm_macros.svh"

package ann_accelerator_uvm_pkg;
  import uvm_pkg::*;
  import ann_accelerator_vectors::*;

  class ann_item extends uvm_sequence_item;
    `uvm_object_utils(ann_item)
    vector_t stimulus;

    function new(string name = "ann_item");
      super.new(name);
    endfunction
  endclass

  class ann_sequence extends uvm_sequence #(ann_item);
    `uvm_object_utils(ann_sequence)
    vector_t vectors[$];
    int tolerance;

    function new(string name = "ann_sequence");
      super.new(name);
    endfunction

    task body();
      ann_item item;
      foreach (vectors[i]) begin
        item = ann_item::type_id::create("item");
        start_item(item);
        item.stimulus = vectors[i];
        finish_item(item);
      end
    endtask
  endclass

  class ann_driver extends uvm_driver #(ann_item);
    `uvm_component_utils(ann_driver)
    virtual ann_accelerator_if vif;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
      ann_item item;
      forever begin
        seq_item_port.get_next_item(item);
        vif.present(item.stimulus);
        vif.retire();
        seq_item_port.item_done();
      end
    endtask
  endclass

  // Observe completions independently of the sequencer and driver.
  class ann_monitor extends uvm_monitor;
    `uvm_component_utils(ann_monitor)
    virtual ann_accelerator_if vif;
    uvm_analysis_port #(sample_t) samples;

    function new(string name, uvm_component parent);
      super.new(name, parent);
      samples = new("samples", this);
    endfunction

    task run_phase(uvm_phase phase);
      forever begin
        @(negedge vif.clk);
        if (vif.rst_n && vif.ready) samples.write(vif.sampled);
      end
    endtask
  endclass

  class ann_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(ann_scoreboard)
    uvm_analysis_imp #(sample_t, ann_scoreboard) observed;
    vector_t expected[$];
    int tolerance;
    int checked = 0;

    function new(string name, uvm_component parent);
      super.new(name, parent);
      observed = new("observed", this);
    endfunction

    function void write(sample_t actual);
      if (checked >= expected.size())
        `uvm_fatal("ANN", "Unexpected completion")
      check_sample(checked, expected[checked], actual, tolerance);
      checked++;
    endfunction
  endclass

  class ann_accelerator_test extends uvm_test;
    `uvm_component_utils(ann_accelerator_test)
    uvm_sequencer #(ann_item) sequencer;
    ann_driver driver;
    ann_monitor monitor;
    ann_scoreboard scoreboard;
    ann_sequence seq;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      sequencer = new("sequencer", this);
      driver = ann_driver::type_id::create("driver", this);
      monitor = ann_monitor::type_id::create("monitor", this);
      scoreboard = ann_scoreboard::type_id::create("scoreboard", this);
      if (!uvm_config_db#(virtual ann_accelerator_if)::get(this, "", "vif", driver.vif))
        `uvm_fatal("ANN", "Missing virtual interface")
      if (!uvm_config_db#(ann_sequence)::get(this, "", "seq", seq))
        `uvm_fatal("ANN", "Missing sequence")
    endfunction

    function void connect_phase(uvm_phase phase);
      driver.seq_item_port.connect(sequencer.seq_item_export);
      monitor.vif = driver.vif;
      scoreboard.expected = seq.vectors;
      scoreboard.tolerance = seq.tolerance;
      monitor.samples.connect(scoreboard.observed);
    endfunction

    task run_phase(uvm_phase phase);
      phase.raise_objection(this);
      driver.vif.reset_dut();
      seq.start(sequencer);
      if (scoreboard.checked == 0 || scoreboard.checked != seq.vectors.size())
        `uvm_fatal("ANN", "Incomplete scoreboard")
      `uvm_info("ANN", $sformatf("PASS %0d vectors", scoreboard.checked), UVM_LOW)
      phase.drop_objection(this);
    endtask
  endclass
endpackage
