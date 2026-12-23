// Transfer sequencer requests to the detector through its virtual interface.
class peripheral_driver extends uvm_driver #(peripheral_sequence_item);
  // Utility declaration
  `uvm_component_utils(peripheral_driver)

  // Virtual Interface
  virtual design_if vif;

  // Constructor
  function new(input string name = "peripheral_driver",  // Instance name in the UVM hierarchy.
               input uvm_component parent = null);
    super.new(name, parent);
  endfunction

  // Build phase
  virtual function void build_phase(  /* Current UVM phase. */ uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual design_if)::get(this, "", "design_if", vif)) begin
      `uvm_fatal("DRIVER", "Could not get vif")
    end
  endfunction

  // Run phase
  virtual task run_phase(uvm_phase phase);
    super.run_phase(phase);

    forever begin
      // Sequence Item method instantiation
      peripheral_sequence_item m_item;

      `uvm_info("DRIVER", $sformatf("Wait for item from sequencer"), UVM_HIGH)
      seq_item_port.get_next_item(m_item);
      drive_item(m_item);
      seq_item_port.item_done();
    end
  endtask

  // Drive the sampled request through the clocking block.
  virtual task drive_item(peripheral_sequence_item m_item);
    @(vif.cb);
    vif.cb.in <= m_item.in;
  endtask
endclass  // Clocked pattern driver.
