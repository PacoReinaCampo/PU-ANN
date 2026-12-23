`include "switch_item.sv"

// Randomize switch requests and wait for driver completion before issuing another.
class generator;
  // Mailbox used to deliver requests to the driver.
  mailbox drv_mbx;
  event   drv_done;
  int     num       = 20;

  // Transaction handle shared with the sequence or monitor.
  switch_item item;

  task run();
    for (int i = 0; i < num; i++) begin
      item = new();
      item.randomize();
      $display("T=%0t [Generator] Loop:%0d/%0d create next item", $time, i + 1, num);
      drv_mbx.put(item);
      @(drv_done);
    end
    $display("T=%0t [Generator] Done generation of %0d items", $time, num);
  endtask
endclass
