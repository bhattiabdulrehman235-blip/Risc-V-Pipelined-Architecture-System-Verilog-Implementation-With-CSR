module pc (
    // in RISC-V, XLEN is typically 32 or 64
    input logic clk,
    input logic rst,
    input logic [31:0] pc_in,
    output logic [31:0] pc_out
);
    // Simple PC register: pc_out follows pc_in on each clock
    always_ff @(posedge clk or posedge rst) begin
        if (rst)
            pc_out <= 32'b0;
        else
            pc_out <= pc_in;
    end
endmodule


