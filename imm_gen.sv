module imm_gen
(
    input logic [31:0] inst,
    output logic [31:0] imm
);

always_comb begin
        case(inst[6:0])
            7'b0010011: imm = {{20{inst[31]}}, inst[31:20]}; // I-type
            7'b0000011: imm = {{20{inst[31]}}, inst[31:20]}; // Load I-type
            7'b0100011: imm = {{20{inst[31]}}, inst[31:25], inst[11:7]}; // S-type
            
            // B-type (Branch) Immediate: imm[12|10:5|4:1|11]
            7'b1100011: imm = {{20{inst[31]}}, inst[7], inst[30:25], inst[11:8], 1'b0};
            
            // J-type (JAL) Immediate: imm[20|10:1|11|19:12]
            7'b1101111: imm = {{12{inst[31]}}, inst[19:12], inst[20], inst[30:21], 1'b0};
            
            // I-type (JALR) Immediate is the same as basic I-type
            7'b1100111: imm = {{20{inst[31]}}, inst[31:20]}; 
            
            default: imm = 32'b0;
        endcase
    end
endmodule