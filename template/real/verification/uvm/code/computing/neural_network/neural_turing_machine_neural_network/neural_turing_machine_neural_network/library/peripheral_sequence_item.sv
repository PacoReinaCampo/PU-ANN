// Bias the serial stimulus toward ones and capture the detector output.
class peripheral_sequence_item extends uvm_sequence_item;
  // Utility declaration
  `uvm_object_utils(peripheral_sequence_item)

  rand bit in;  // Input samples driving the model.
  bit      out;  // Output samples from the design under test.

  virtual function string convert2str();  // Render the transaction fields for diagnostics.
    return $sformatf("in=%0d, out=%0d", in, out);
  endfunction

  // Constructor
  function new(  /* UVM instance name. */ string name = "peripheral_sequence_item");
    super.new(name);
  endfunction

  // Constraints
  constraint c1 {
    in dist {
      0 :/ 20,
      1 :/ 80
    };
  }
endclass
