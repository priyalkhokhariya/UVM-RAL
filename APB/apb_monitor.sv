import uvm_pkg::*;
`include "uvm_macros.svh"

class apb_monitor extends uvm_monitor;
  `uvm_component_utils(apb_monitor)
 
  virtual apb_inf vif;
  uvm_analysis_port #(apb_seq_item) ap;
 
  function new(string name, uvm_component parent);
    super.new(name, parent);
    ap = new("ap", this);
  endfunction
 
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual apb_inf)::get(this, "", "vif", vif))
      `uvm_fatal("MONITOR", "Virtual interface not found in config_db")
  endfunction
 
  task run_phase(uvm_phase phase);
    apb_seq_item tx;
    forever begin
      @(posedge vif.clk);
      if (vif.psel && vif.penable && vif.pready) begin
        tx = apb_seq_item::type_id::create("tx", this);
        tx.addr  = vif.paddr;
        tx.write = vif.pwrite;
        tx.data  = vif.pwrite ? vif.pwdata : vif.prdata;
        ap.write(tx);
        `uvm_info("MONITOR", $sformatf("%s addr=0x%0h  data=0x%0h",
          (vif.pwrite ? "WRITE" : "READ "), tx.addr, tx.data), UVM_MEDIUM)
      end
    end
  endtask
endclass
