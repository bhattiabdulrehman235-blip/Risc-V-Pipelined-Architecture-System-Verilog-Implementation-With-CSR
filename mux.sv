module mux2
(
    input logic [31:0] in0,   // R-type register value
    input logic [31:0] in1,   // I-type immediate
    input logic sel,           // 0 = R-type, 1 = I-type
    output logic [31:0] out
);

always_comb
begin
    case(sel)
        1'b0: out = in0;  // Select R-type operand
        1'b1: out = in1;  // Select I-type immediate
        default: out = 32'b0;
    endcase
end

endmodule
