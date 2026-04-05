import uvm_pkg::*;
`include "uvm_macros.svh"

class apb_driver extends uvm_driver #(apb_seq_item);
  `uvm_component_utils(apb_driver)
 
  virtual apb_inf vif;
 
  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction
 
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual apb_inf)::get(this, "", "vif", vif))
      `uvm_fatal("DRIVER", "Virtual interface not found in config_db")
  endfunction
 
  task run_phase(uvm_phase phase);
    apb_seq_item tx;
 
    // initialise bus
    vif.psel    <= 0;
    vif.penable <= 0;
    vif.pwrite  <= 0;
    vif.paddr   <= 0;
    vif.pwdata  <= 0;
 
    // wait for reset de-assertion
    @(posedge vif.presetn);
    @(posedge vif.clk);
 
    forever begin
      seq_item_port.get_next_item(tx);
      if (tx.write) apb_write(tx);
      else          apb_read(tx);
      seq_item_port.item_done();
    end
  endtask
 
  task apb_write(apb_seq_item tx);
    @(posedge vif.clk);
    vif.psel    <= 1;
    vif.penable <= 0;
    vif.paddr   <= tx.addr;
    vif.pwrite  <= 1;
    vif.pwdata  <= tx.data;
 
    @(posedge vif.clk);
    vif.penable <= 1;
 
 
    @(posedge vif.clk);
    vif.psel    <= 0;
    vif.penable <= 0;
    `uvm_info("DRIVER", $sformatf("WRITE addr=0x%0h  data=0x%0h", tx.addr, tx.data), UVM_MEDIUM)
  endtask
 
  task apb_read(apb_seq_item tx);
    @(posedge vif.clk);
    vif.psel    <= 1;
    vif.penable <= 0;
    vif.paddr   <= tx.addr;
    vif.pwrite  <= 0;
 
    @(posedge vif.clk);
    vif.penable <= 1;
 
    @(posedge vif.clk);
    tx.data  = vif.prdata;
    vif.psel    <= 0;
    vif.penable <= 0;
    `uvm_info("DRIVER", $sformatf("READ  addr=0x%0h  data=0x%0h", tx.addr, tx.data), UVM_MEDIUM)
  endtask
endclass
