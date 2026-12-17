`timescale 1ns/1ps

// Select the ANN controller and the standard model_fnn and model_lstm variants.
// Compile the DUT, tasks/verilog/library/ann_model_vectors.sv, tasks/verilog/application/intelligence/ann_model_intelligence_design.sv,
// classes/library/ann_model_classes_pkg.sv and classes/application/intelligence/ann_model_intelligence_classes_design.sv first.
module ann_model_intelligence_classes_testbench;
  import ann_model_vectors::*;
  import ann_model_intelligence_data::*;
  import ann_model_classes_pkg::*;

  bit clk = 0;
  bit finished = 0;
  initial while (!finished) #5 clk = ~clk;

  ann_model_if vif (clk);
  ann_model_intelligence_classes_design binding_i (vif);

  initial begin
    ann_driver driver;
    ann_monitor monitor;
    ann_scoreboard scoreboard;
    vector_t v;
    driver = new(vif);
    monitor = new(vif);
    scoreboard = new();
    vif.reset_dut();
    for (int i = 0; i < COUNT; i++) begin
      v = get_vector(i);
      driver.drive(v);
      scoreboard.compare(v, monitor.observe(v), TOLERANCE);
      vif.retire();
    end
    if (scoreboard.checked != COUNT) $fatal(1, "Incomplete scoreboard");
    $display("PASS ann_model_intelligence_classes %0d vectors", COUNT);
    finished = 1;
  end
endmodule
