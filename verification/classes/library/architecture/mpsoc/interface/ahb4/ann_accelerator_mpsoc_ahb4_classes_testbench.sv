`timescale 1ns/1ps

module ann_accelerator_mpsoc_ahb4_classes_testbench;
  import ann_accelerator_vectors::*;
  import ann_accelerator_mpsoc_ahb4_data::*;
  import ann_accelerator_classes_pkg::*;

  wire clk;
  bit finished = 0;
  ann_accelerator_mpsoc_classes_clock clock_i (finished, clk);

  ann_accelerator_if vif (clk);
  ann_accelerator_mpsoc_ahb4_classes_design binding_i (vif);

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
    $display("PASS ann_accelerator_mpsoc_ahb4_classes %0d vectors", COUNT);
    finished = 1;
  end
endmodule
