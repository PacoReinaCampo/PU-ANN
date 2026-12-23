////////////////////////////////////////////////////////////////////////////////
// SEQUENCE: incr_read_byte_seq
////////////////////////////////////////////////////////////////////////////////

import peripheral_ahb4_pkg::*;

// Generate bus transactions for the incr read byte sequence.
class incr_read_byte_seq extends ubus_base_sequence;

  function new(  /* UVM instance name. */ string name = "incr_read_byte_seq");
    super.new(name);
  endfunction : new

  `uvm_object_utils(incr_read_byte_seq)

  // Sequence handle for the requested read transfer.
  read_byte_seq read_byte_seq0;

  rand int unsigned count;  // Count transactions in this sequence.
  constraint count_ct {(count < 20);}
  rand bit [HADDR_SIZE-1:0] start_address;  // First address of the transfer sequence.
  rand int unsigned incr_transmit_del = 0;  // Additional delay between transfers.
  constraint transmit_del_ct {(incr_transmit_del <= 10);}

  virtual task body();  // Issue sequence items in the order required by this test.
    `uvm_info(get_type_name(), $sformatf("%s starting with count = %0d", get_sequence_path(), count), UVM_MEDIUM);
    // Repeat transfers using the configured count.
    repeat (count) begin : blk_repeat_transfers
      `uvm_do_with(read_byte_seq0,
                   { read_byte_seq0.start_addr == start_address; read_byte_seq0.transmit_del == incr_transmit_del; })
      // First address of the transfer sequence.
      start_address++;
    end : blk_repeat_transfers
  endtask : body

endclass : incr_read_byte_seq

////////////////////////////////////////////////////////////////////////////////
// SEQUENCE: incr_write_byte_seq
////////////////////////////////////////////////////////////////////////////////

// Generate bus transactions for the incr write byte sequence.
class incr_write_byte_seq extends ubus_base_sequence;

  function new(  /* UVM instance name. */ string name = "incr_write_byte_seq");
    super.new(name);
  endfunction : new

  `uvm_object_utils(incr_write_byte_seq)

  // Sequence handle for the requested write transfer.
  write_byte_seq write_byte_seq0;

  rand int unsigned count;  // Count transactions in this sequence.
  constraint count_ct {(count < 20);}
  rand bit [HADDR_SIZE-1:0] start_address;  // First address of the transfer sequence.
  rand int unsigned incr_transmit_del = 0;  // Additional delay between transfers.
  constraint transmit_del_ct {(incr_transmit_del <= 10);}

  virtual task body();  // Issue sequence items in the order required by this test.
    `uvm_info(get_type_name(), $sformatf("%s starting with count = %0d", get_sequence_path(), count), UVM_MEDIUM);
    // Repeat transfers using the configured count.
    repeat (count) begin : blk_repeat_transfers
      `uvm_do_with(write_byte_seq0,
                   { write_byte_seq0.start_addr == start_address; write_byte_seq0.transmit_del == incr_transmit_del; })
      // First address of the transfer sequence.
      start_address++;
    end : blk_repeat_transfers
  endtask : body

endclass : incr_write_byte_seq

////////////////////////////////////////////////////////////////////////////////
// SEQUENCE: incr_read_write_read_seq
////////////////////////////////////////////////////////////////////////////////

// Generate bus transactions for the incr read write read sequence.
class incr_read_write_read_seq extends ubus_base_sequence;

  function new(  /* UVM instance name. */ string name = "incr_read_write_read_seq");
    super.new(name);
  endfunction : new

  `uvm_object_utils(incr_read_write_read_seq)

  // Sequence handle for the first read burst.
  incr_read_byte_seq  read0;
  incr_write_byte_seq write0;

  virtual task body();  // Issue sequence items in the order required by this test.
    `uvm_info(get_type_name(), $sformatf("%s starting sequence", get_sequence_path()), UVM_MEDIUM);
    `uvm_do(read0)
    `uvm_do(write0)
    `uvm_do(read0)
    // Read back after the write sequence.
  endtask : body

endclass : incr_read_write_read_seq

////////////////////////////////////////////////////////////////////////////////
// SEQUENCE: r8_w8_r4_w4_seq
////////////////////////////////////////////////////////////////////////////////

// Generate bus transactions for the r8 w8 r4 w4 sequence.
class r8_w8_r4_w4_seq extends ubus_base_sequence;

  function new(  /* UVM instance name. */ string name = "r8_w8_r4_w4_seq");
    super.new(name);
  endfunction : new

  `uvm_object_utils(r8_w8_r4_w4_seq)

  // Sequence handle for the requested read transfer.
  read_word_seq         read_word_seq0;
  read_double_word_seq  read_double_word_seq0;
  write_word_seq        write_word_seq0;
  write_double_word_seq write_double_word_seq0;

  rand bit [15:0] start_address;  // First address of the transfer sequence.

  constraint start_address_ct {(start_address == 16'h4000);}

  virtual task body();  // Issue sequence items in the order required by this test.
    `uvm_info(get_type_name(), $sformatf("%s starting...", get_sequence_path()), UVM_MEDIUM);
    `uvm_do_with(read_double_word_seq0,
                 { read_double_word_seq0.start_addr == start_address; read_double_word_seq0.transmit_del == 2; })
    `uvm_do_with(write_double_word_seq0,
                 { write_double_word_seq0.start_addr == start_address; write_double_word_seq0.transmit_del == 4; })
    // First address of the transfer sequence.
    start_address = start_address + 8;
    `uvm_do_with(read_word_seq0, { read_word_seq0.start_addr == start_address; read_word_seq0.transmit_del == 6; })
    `uvm_do_with(write_word_seq0, { write_word_seq0.start_addr == start_address; write_word_seq0.transmit_del == 8; })
    // Complete both transfer widths.
  endtask : body

endclass : r8_w8_r4_w4_seq

////////////////////////////////////////////////////////////////////////////////
// SEQUENCE: read_modify_write_seq
////////////////////////////////////////////////////////////////////////////////

// Generate bus transactions for the read modify write sequence.
class read_modify_write_seq extends ubus_base_sequence;

  function new(  /* UVM instance name. */ string name = "read_modify_write_seq");
    super.new(name);
  endfunction : new

  `uvm_object_utils(read_modify_write_seq)

  // Sequence handle for the requested read transfer.
  read_byte_seq  read_byte_seq0;
  write_byte_seq write_byte_seq0;

  rand bit [HADDR_SIZE-1:0] addr_check;  // Retain the address for the matching response check.
  bit      [HDATA_SIZE-1:0] m_data0_check;  // Saved byte for the readback check.

  virtual task body();  // Issue sequence items in the order required by this test.
    `uvm_info(get_type_name(), $sformatf("%s starting...", get_sequence_path()), UVM_MEDIUM);

    // READ A RANDOM LOCATION
    `uvm_do_with(read_byte_seq0, {read_byte_seq0.transmit_del == 0; })
    // Retain the address for the matching response check.
    addr_check    = read_byte_seq0.rsp.addr;
    m_data0_check = read_byte_seq0.rsp.data[0] + 1;

    // WRITE MODIFIED READ DATA
    `uvm_do_with(write_byte_seq0, { write_byte_seq0.start_addr == addr_check; write_byte_seq0.data0 == m_data0_check; })

    // READ MODIFIED WRITE DATA
    `uvm_do_with(read_byte_seq0, { read_byte_seq0.start_addr == addr_check; })
    a_readback :
    assert (m_data0_check == read_byte_seq0.rsp.data[0])
    else
      `uvm_error(get_type_name(), $sformatf(
                 "%s Read Modify Write Read error!\n\tADDR: %h, EXP: %h, ACT: %h",
                 get_sequence_path(),
                 addr_check,
                 m_data0_check,
                 read_byte_seq0.rsp.data[0]));
    // Read back the modified byte.
  endtask : body

endclass : read_modify_write_seq

////////////////////////////////////////////////////////////////////////////////
// SEQUENCE: loop_read_modify_write_seq
////////////////////////////////////////////////////////////////////////////////

// Generate bus transactions for the loop read modify write sequence.
class loop_read_modify_write_seq extends ubus_base_sequence;

  // Number of sequence iterations requested by the test.
  int itr;

  function new(  /* UVM instance name. */ string name = "loop_read_modify_write_seq");
    super.new(name);
  endfunction : new

  `uvm_object_utils(loop_read_modify_write_seq)

  // Read-modify-write sequence handle.
  read_modify_write_seq rmw_seq;

  virtual task body();  // Issue sequence items in the order required by this test.
    // Read the configured iteration count for this sequence.
    void'(uvm_config_db#(int)::get(null, get_full_name(), "itr", itr));
    `uvm_info(get_type_name(), $sformatf("%s starting...itr = %0d", get_sequence_path(), itr), UVM_NONE);
    // Index the active test iteration.
    for (int i = 0; i < itr; i++) begin
      `uvm_do(rmw_seq)
    end
  endtask : body

endclass : loop_read_modify_write_seq
