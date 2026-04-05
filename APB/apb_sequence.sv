import uvm_pkg::*;
`include "uvm_macros.svh"

class apb_sequence extends uvm_sequence#(apb_seq_item);
      `uvm_object_utils(apb_sequence)

      function new(string name ="apb_sequence");
               super.new(name);
      endfunction

      task body();
           apb_seq_item tx;
             repeat(5) begin
	        tx=apb_seq_item::type_id::create("tx");
		start_item(tx);
		assert(tx.randomize());
		finish_item(tx);
	     end
      endtask
endclass
