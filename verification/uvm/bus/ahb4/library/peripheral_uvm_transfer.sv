////////////////////////////////////////////////////////////////////////////////
// peripheral_uvm transfer enums, parameters, and events
////////////////////////////////////////////////////////////////////////////////

import peripheral_ahb4_pkg::*;

// Classify requests by transfer direction.
typedef enum {
  NOP,
  READ,
  WRITE
} ubus_read_write_t;

////////////////////////////////////////////////////////////////////////////////
// CLASS: peripheral_uvm_transfer
////////////////////////////////////////////////////////////////////////////////

// Describe address, direction, delay and payload for a single bus transaction.
class peripheral_uvm_transfer extends uvm_sequence_item;

  rand bit [HADDR_SIZE-1:0] addr;  // Monitored transfer address.
  rand ubus_read_write_t read_write;  // Direction of the bus transaction.
  rand int unsigned size;  // Number of bytes transferred.
  rand bit [HDATA_SIZE-1:0] data[];  // Payload byte for this transfer.
  rand bit [3:0] wait_state[];  // Delay before the next response.
  rand int unsigned error_pos;  // Beat selected for error injection.
  rand int unsigned transmit_delay = 0;  // Cycles to wait before transmission.
  string master = "";  // Name of the selected master.
  string slave = "";  // Name of the addressed slave.

  constraint c_read_write {read_write inside {READ, WRITE};}
  constraint c_size {size inside {1, 2, 4, 8};}
  constraint c_data_wait_size {
    data.size() == size;
    wait_state.size() == size;
  }
  constraint c_transmit_delay {transmit_delay <= 10;}

  `uvm_object_utils_begin(peripheral_uvm_transfer)
    `uvm_field_int(addr, UVM_DEFAULT)
    `uvm_field_enum(ubus_read_write_t, read_write, UVM_DEFAULT)
    `uvm_field_int(size, UVM_DEFAULT)
    `uvm_field_array_int(data, UVM_DEFAULT)
    `uvm_field_array_int(wait_state, UVM_DEFAULT)
    `uvm_field_int(error_pos, UVM_DEFAULT)
    `uvm_field_int(transmit_delay, UVM_DEFAULT)
    `uvm_field_string(master, UVM_DEFAULT | UVM_NOCOMPARE)
    `uvm_field_string(slave, UVM_DEFAULT | UVM_NOCOMPARE)
  `uvm_object_utils_end

  // new - constructor
  function new(  /* UVM instance name. */ string name = "peripheral_uvm_transfer_inst");
    super.new(name);
  endfunction : new

endclass : peripheral_uvm_transfer
