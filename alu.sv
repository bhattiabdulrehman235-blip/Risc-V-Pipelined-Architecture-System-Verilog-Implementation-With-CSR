module alu
(
    input logic[31:0] opr_a,
    input logic[31:0] opr_b,
    input logic[3:0] aloop,  // Control Signal
    output logic[31:0] alu_res, // <-- COMMA ADDED HERE
    //  New Control Signals
    input logic [2:0] br_op,    // Branch Operation (from controller)
    output logic branch_res      // Branch Comparison Result
);

logic [32:0] sub_res_ext;

always_comb 
begin
    // ... (Existing ALU Logic)
    case(aloop)
        4'b0000: alu_res = opr_a + opr_b;                    // ADD
        4'b0001: alu_res = opr_a - opr_b;                    // SUB
        4'b0010: alu_res = opr_a << opr_b[4:0];              // SLL
        4'b0011: alu_res = ($signed(opr_a) < $signed(opr_b)) ? 32'd1 : 32'd0; // SLT (signed)
        4'b0100: alu_res = (opr_a < opr_b) ? 32'd1 : 32'd0;  // SLTU (unsigned)
        4'b0101: alu_res = opr_a ^ opr_b;                    // XOR
        4'b0110: alu_res = opr_a >> opr_b[4:0];              // SRL (logical)
        4'b0111: alu_res = $signed(opr_a) >>> opr_b[4:0];    // SRA (arithmetic)
        4'b1000: alu_res = opr_a | opr_b;                    // OR
        4'b1001: alu_res = opr_a & opr_b;                    // AND
        default: alu_res = 32'b0;                          // NOP / Undefined
    endcase
end

//Branch Comparison Logic (for B-type: BEQ, BNE, etc.)
always_comb
begin
    logic not_zero;
    logic neg_res;
    logic overflow;


    sub_res_ext = {1'b0, opr_a} + {1'b1, ~opr_b} + 33'd1; 
    

    not_zero = |alu_res; // Z-flag is set if result is zero
    neg_res = alu_res[31]; // N-flag (MSB of result)
    
    // Signed Overflow Check (V-flag)

    overflow = (opr_a[31] & ~opr_b[31] & ~alu_res[31]) | (~opr_a[31] & opr_b[31] & alu_res[31]);

    // Evaluate branch condition based on br_op
    case (br_op)
        3'b000: branch_res = ~not_zero;                                        // BR_EQ (A == B)
        3'b001: branch_res = not_zero;                                         // BR_NE (A != B)
        3'b010: branch_res = (neg_res ^ overflow);                             // BR_LT (A < B Signed)
        3'b011: branch_res = ~(neg_res ^ overflow);                            // BR_GE (A >= B Signed)
        3'b100: branch_res = ~sub_res_ext[32];                                 // BR_LTU (A < B Unsigned: No Carry/Borrow)
        3'b101: branch_res = sub_res_ext[32];                                  // BR_GEU (A >= B Unsigned: Carry/Borrow)
        default: branch_res = 1'b0;
    endcase
end

endmodule