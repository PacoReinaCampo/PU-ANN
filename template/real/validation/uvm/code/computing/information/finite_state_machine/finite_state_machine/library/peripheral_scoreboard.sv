// Compare the observed match indication with the configured reference pattern.
class peripheral_scoreboard extends uvm_scoreboard;
  // Utility declaration
  `uvm_component_utils(peripheral_scoreboard)

  // Reference pattern for checking observed output.
  bit [3:0] ref_pattern;
  bit [3:0] act_pattern;

  // Predicted output for the current input pattern.
  bit exp_out;

  // Receive transactions from the monitor analysis port.
  uvm_analysis_imp #(peripheral_sequence_item, peripheral_scoreboard) m_analysis_imp;

  // Constructor
  function new(input string name = "peripheral_scoreboard",  // Instance name in the UVM hierarchy.
               input uvm_component parent = null);
    super.new(name, parent);
  endfunction

  // Build phase
  virtual function void build_phase(  /* Current UVM phase. */ uvm_phase phase);
    super.build_phase(phase);

    m_analysis_imp = new("m_analysis_imp", this);
    if (!uvm_config_db#(bit [3:0])::get(this, "*", "ref_pattern", ref_pattern)) begin
      `uvm_fatal("SCOREBOARD", "Did not get ref_pattern !")
    end
  endfunction

  virtual function write(  /* Observed transaction. */ peripheral_sequence_item item);
    act_pattern = act_pattern << 1 | item.in;

    `uvm_info("SCOREBOARD", $sformatf("in=%0d out=%0d ref=0b%0b act=0b%0b", item.in, item.out, ref_pattern, act_pattern
              ), UVM_LOW)

    // Always check that expected out value is the actual observed value
    // Since it takes 1 clock for out to be updated after pattern match,
    // do the check first and then update exp_out value
    if (item.out != exp_out) begin
      `uvm_error("SCOREBOARD", $sformatf("ERROR ! out=%0d exp=%0d", item.out, exp_out))
    end else begin
      `uvm_info("SCOREBOARD", $sformatf("PASS ! out=%0d exp=%0d", item.out, exp_out), UVM_HIGH)
    end

    // If current index has reached the full pattern, then set exp_out to be 1
    // which will be checked in the next clock. If pattern is not complete, keep
    // exp_out to zero
    if (!(ref_pattern ^ act_pattern)) begin
      `uvm_info("SCOREBOARD", $sformatf("Pattern found to match, next out should be 1"), UVM_LOW)
      exp_out = 1;
      // Assert the prediction for a complete match.
    end else  /* Pattern mismatch. */ begin
      exp_out = 0;
    end

  endfunction  // Prediction applies to the next clock.
endclass
