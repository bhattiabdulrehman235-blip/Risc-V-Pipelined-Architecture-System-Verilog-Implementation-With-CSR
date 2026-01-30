module data_mem(
  input logic [31:0] addr,     // Taking Address From ALU 
  input logic [31:0] wdata,    // Data To Be Written To Memory
  output logic [31:0] rdata,   // Data Read From Memory
  input logic dm_rd,          // Flag to read Data
  input logic dm_wr,            // Flag to write data
  input logic [2:0] funct3,
  input logic clk
);

logic [31:0] data_mem [32]; // Internal declaration must follow port list

//async read
always_comb
begin
     if(dm_rd)
     case (funct3)
        3'b000: rdata = {{24{data_mem[addr][7]}}, data_mem[addr][7:0]};           // LB
        3'b001: rdata = {{16{data_mem[addr][15]}}, data_mem[addr][15:0]};         // LH
        3'b010: rdata = data_mem[addr];                                            // LW
        3'b100: rdata = {24'b0, data_mem[addr][7:0]};                              // LBU
        3'b101: rdata = {16'b0, data_mem[addr][15:0]};                             // LHU
        default: rdata = 32'b0;
    endcase
    else rdata = 32'b0; // Default when not reading
end

//synchronous write
always_ff @(posedge clk)
begin
    if(dm_wr)
    begin
        case (funct3)
            3'b000: data_mem[addr][7:0] <= wdata[7:0]; // SB
            3'b001: data_mem[addr][15:0] <= wdata[15:0]; // SH
            3'b010: data_mem[addr] <= wdata; // SW
            default: ;
        endcase
    end
end

endmodule