module apb_register_m (
    input wire pclk,
    input wire presetn,
    input wire psel,
    input wire penable,
    input wire pwrite,
    input wire [31:0] paddr,
    input wire [31:0] pwdata,
    output reg [31:0] prdata,
    output wire pready
);

    // Always ready
    assign pready = 1'b1;

    // -------------------------------
    // Registers
    // -------------------------------
    reg [31:0] ctrl_reg;
    reg [31:0] DATA_REG;
    reg [31:0] DATA_OUT;

    
    reg done, busy, error;
    
    // Status Register Construction (Address 0x0C)
    wire [31:0] STATUS_REG;
    assign STATUS_REG = {29'd0, error, busy, done};

    // -------------------------------
    // APB ACCESS DETECT
    // -------------------------------
    wire access = psel && penable;

    // -------------------------------
    // WRITE LOGIC
    // -------------------------------
    always @(posedge pclk or negedge presetn) begin
        if (!presetn) begin
            ctrl_reg   <= 32'h0;
            DATA_REG   <= 32'h0;
           
        end
        else if (access && pwrite) begin
            case (paddr)
                //32'h0:  ctrl_reg   <= pwdata;
                32'h0:  ctrl_reg <= {ctrl_reg[31:1], pwdata[0]};
                32'h4:  DATA_REG   <= pwdata;
                
                default: ;
            endcase
        end
    end

    // -------------------------------
    // START PULSE (from CTRL write bit 0)
    // -------------------------------
    wire start_pulse = (access && pwrite && (paddr == 32'h0) && pwdata[0]);

    // -------------------------------
    // BUSY LOGIC
    // -------------------------------
    always @(posedge pclk or negedge presetn) begin
        if (!presetn)
            busy <= 0;
        else if (start_pulse)
            busy <= 1;
        else if (done)
            busy <= 0;
    end

    // -------------------------------
    // SIMPLE OPERATION COUNTER
    // -------------------------------
    reg [3:0] op_cnt;
    always @(posedge pclk or negedge presetn) begin
        if (!presetn)
            op_cnt <= 0;
        else if (busy)
            op_cnt <= op_cnt + 1;
        else
            op_cnt <= 0;
    end

    // -------------------------------
    // DATA TRANSFER & DONE LOGIC (W1C integrated)
    // -------------------------------
    always @(posedge pclk or negedge presetn) begin
        if (!presetn) begin
            DATA_OUT <= 0;
            done     <= 0;
        end
        else begin
            // Normal Operation: Transfer data after 7 cycles
            if (op_cnt == 4'd7) begin
                DATA_OUT <= DATA_REG;
                done     <= 1;
            end
            // W1C Clear Logic: writing '1' to 0x10 bit 0 clears 'done'
            else if (access && pwrite && (paddr == 32'h10) && pwdata[0]) begin
                done <= 0; 
            end
        end
    end

    // -------------------------------
    // ERROR LOGIC (W1C integrated)
    // -------------------------------
    always @(posedge pclk or negedge presetn) begin
        if (!presetn)
            error <= 0;
        else begin
            // Error condition: Start pulse triggered while busy
            if (start_pulse && busy)
                error <= 1;
            // W1C Clear Logic: writing '1' to 0x10 bit 1 clears 'error'
            else if (access && pwrite && (paddr == 32'h10) && pwdata[1])
                error <= 0;
        end
    end

   
    // -------------------------------
     always @(posedge pclk or negedge presetn) begin
    if (!presetn)
    	prdata <= 0;
    else if (psel && !pwrite) begin
          case (paddr)
               // 32'h0:  prdata <= {31'h0, ctrl_reg[0]};
                32'h0:  prdata <= ctrl_reg;
                32'h4:  prdata <= DATA_REG;
                32'h8:  prdata <= DATA_OUT;
                32'hC:  prdata <= STATUS_REG;
                default: prdata <= 32'h0;
            endcase
    end
   end
endmodule

