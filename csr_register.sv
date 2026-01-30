module csr_regfile (
    input  logic        clk,
    input  logic        rst_n,
    
    // Interface from Execute Stage
    input  logic [11:0] csr_addr,      
    input  logic [31:0] csr_wdata,     
    input  logic        csr_wr_en,     
    input  logic        csr_rd_en,     
    
    // Trap/Exception Inputs from Diagram
    input  logic [31:0] pc_val,        
    input  logic        exception_occ, 
    input  logic [31:0] mcause_in,     
    input  logic        is_mret,       
    
    // Outputs according to Datapath Diagram
    output logic [31:0] csr_rdata,     
    output logic        epc_taken,     
    output logic [31:0] epc_evec       
);

    logic [31:0] csr_mem [0:4];
    logic [2:0]  idx;

    // Address to Index Mapping
    always_comb begin
        case (csr_addr)
            12'h300: idx = 3'd0; // mstatus
            12'h304: idx = 3'd1; // mie
            12'h305: idx = 3'd2; // mtvec
            12'h341: idx = 3'd3; // mepc
            12'h342: idx = 3'd4; // mcause
            default: idx = 3'd7; 
        endcase
    end

    // Read Logic
    assign csr_rdata = (csr_rd_en && idx <= 4) ? csr_mem[idx] : 32'b0;

    // Write and Hardware Trap Updates
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            csr_mem[0] <= 32'b0;
            csr_mem[1] <= 32'b0;
            csr_mem[2] <= 32'b0;
            csr_mem[3] <= 32'b0;
            csr_mem[4] <= 32'b0;
        end else begin
            if (csr_wr_en && idx <= 4) begin
                csr_mem[idx] <= csr_wdata;
            end
            
            if (exception_occ) begin
                csr_mem[3] <= pc_val;    // mepc saves current PC
                csr_mem[4] <= mcause_in; // mcause saves cause
            end
        end
    end

    // PC Control Logic (Blue lines in your diagram)
    always_comb begin
        if (exception_occ) begin
            epc_taken = 1'b1;
            epc_evec  = csr_mem[2] + (mcause_in << 2); // mtvec + offset
        end else if (is_mret) begin
            epc_taken = 1'b1;
            epc_evec  = csr_mem[3]; // return to mepc
        end else begin
            epc_taken = 1'b0;
            epc_evec  = 32'b0;
        end
    end

endmodule