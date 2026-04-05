
interface apb_inf(input clk);
     logic [31:0] paddr;
     logic [31:0] pwdata;
     logic [31:0] prdata;
     logic        pwrite;
     logic        penable;
     logic        pready;
     logic        psel;
     logic        presetn;
endinterface
