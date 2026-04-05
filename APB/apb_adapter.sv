import uvm_pkg::*;
`include "uvm_macros.svh"

class apb_adapter extends uvm_reg_adapter;
    `uvm_object_utils(apb_adapter)
    
    function new(string name="apb_adapter");
            super.new(name);
    endfunction

    virtual function uvm_sequence_item reg2bus(const ref uvm_reg_bus_op rw);
          apb_seq_item tx;
	  tx=apb_seq_item::type_id::create("tx");
	  tx.write = (rw.kind==UVM_WRITE) ? 1'b1 : 1'b0;
	  tx.addr =rw.addr;
	  tx.data = rw.data;
          `uvm_info("adapter",$sformatf("reg2bus addr=%0h , data=%0h ",tx.addr,tx.data),UVM_MEDIUM)
	  return tx;
    endfunction

     
    virtual function void bus2reg(uvm_sequence_item bus_item, ref uvm_reg_bus_op rw);
           apb_seq_item tx;

	   if(!$cast(tx,bus_item))begin
	           `uvm_fatal("bus2reg adapter","casting failed")
	   end

	   rw.kind = (tx.write==1'b1) ? UVM_WRITE : UVM_READ;
	   rw.addr = tx.addr;
	  //rw.data   = (tx.write == 1'b1) ? tx.data : tx.prdata; 
	   rw.data = tx.data;
	   rw.status = UVM_IS_OK;
	   `uvm_info("adapter",$sformatf("bus2reg addr=%0h , data=%0h , kind=%s , status=%s",rw.addr,rw.data,rw.kind.name(),rw.status.name()),UVM_MEDIUM)
    endfunction
endclass

