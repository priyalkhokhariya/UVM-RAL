//`include "design.sv"
//`include "uvm_macros.svh"
//`include "apb_pkg.sv"
//`include "apb_intf.sv"

`include "DUT/design.sv"
`include "APB/apb_pkg.sv"
`include "APB/apb_intf.sv"
import uvm_pkg::*;
import apb_pkg::*;


module top;
 
  bit clk;
  always #15 clk = ~clk;
 
  apb_inf vif (.clk(clk));
 
  apb_register_m dut (
    .pclk    (clk),
    .presetn (vif.presetn),
    .psel    (vif.psel),
    .penable (vif.penable),
    .pwrite  (vif.pwrite),
    .paddr   (vif.paddr),
    .pwdata  (vif.pwdata),
    .prdata  (vif.prdata),
    .pready  (vif.pready)
  );
 
  initial begin
    vif.presetn = 0;
    repeat(5) @(posedge clk);
    vif.presetn = 1;
    `uvm_info("TOP", "Reset released", UVM_NONE)
  end
 
  initial begin
    uvm_config_db#(virtual apb_inf)::set(null, "*", "vif", vif);
    run_test("data_reg_test");
  end
  
  initial begin
  $dumpfile("dump.vcd");
  $dumpvars(0, top);
end
 
endmodule
