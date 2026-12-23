// Send randomized detector inputs through the sequencer.
class peripheral_sequence extends uvm_sequence;
  // Utility declaration
  `uvm_object_utils(peripheral_sequence)

  // Configuration total number of items to be sent
  rand int num;  // Number of items generated for the test.

  // Constructor
  function new(  /* UVM instance name. */ string name = "peripheral_sequence");
    super.new(name);
  endfunction

  // Constraints
  constraint c1 {soft num inside {[10 : 50]};}

  // Sequence body
  virtual task body();  // Issue sequence items in the order required by this test.
    for (int i = 0; i < num; i++) begin
      // Sequence Item method instantiation
      peripheral_sequence_item m_item = peripheral_sequence_item::type_id::create("m_item");

      // Request permission to send the next sequence item.
      start_item(m_item);
      m_item.randomize();
      `uvm_info("SEQUENCE", $sformatf("Generate new item: %s", m_item.convert2str()),  /* Per-item trace. */ UVM_HIGH)
      finish_item(m_item);
    end
    `uvm_info("SEQUENCE", $sformatf("Done generation of %0d items", num), UVM_LOW)
  endtask
endclass
