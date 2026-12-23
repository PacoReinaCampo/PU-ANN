// Sample overlapping address and response phases into the scoreboard mailbox.
class monitor;
  // Shared interface for driving requests and sampling responses.
  virtual switch_if vif;
  mailbox           scb_mbx;
  semaphore         address_lock;

  function new();
    address_lock = new(1);
  endfunction

  // Execute the component transaction loop.
  task run();
    $display("T=%0t [Monitor] starting ...", $time);

    // To get a pipeline effect of transfers, fork two threads
    // where each thread uses a semaphore for the address phase
    fork : blk_sample_transfers
      // Start independent sampling on the selected port.
      sample_port("Thread0");
      sample_port("Thread1");
    join
  endtask

  // Start independent sampling on the selected port.
  task sample_port(  /* Port identifier. */ string tag = "");
    // This task monitors the interface for a complete
    // transaction and pushes into the mailbox when the
    // transaction is complete
    forever begin
      @(posedge vif.clk);
      if (vif.rstn & vif.vld) begin
        // Transaction handle shared with the sequence or monitor.
        switch_item item = new;
        address_lock.get();
        item.addr = vif.addr;
        item.data = vif.data;
        $display("T=%0t [Monitor] %s First part over", $time, tag);
        @(posedge vif.clk);
        address_lock.put();
        item.addr_a = vif.addr_a;
        item.data_a = vif.data_a;
        item.addr_b = vif.addr_b;
        item.data_b = vif.data_b;
        $display("T=%0t [Monitor] %s Second part over", $time, tag);
        scb_mbx.put(item);
        item.print({"Monitor_", tag});
      end
    end
  endtask
endclass
