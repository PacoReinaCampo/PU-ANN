// Drive switch transfers from the generator mailbox and signal completion.
class driver;
  // Shared interface for driving requests and sampling responses.
  virtual switch_if vif;
  event             drv_done;
  mailbox           drv_mbx;

  // Execute the component transaction loop.
  task run();
    $display("T=%0t [Driver] starting ...", $time);
    @(posedge vif.clk);

    // Try to get a new transaction every time and then assign
    // packet contents to the interface. But do this only if the
    // design is ready to accept new transactions
    forever begin
      // Transaction handle shared with the sequence or monitor.
      switch_item item;

      $display("T=%0t [Driver] waiting for item ...", $time);
      drv_mbx.get(item);
      item.print("Driver");

      vif.vld  <= 1;
      vif.addr <= item.addr;
      vif.data <= item.data;

      // When transfer is over, raise the done event
      @(posedge vif.clk);
      vif.vld <= 0;
      ->drv_done;
    end
  endtask
endclass
