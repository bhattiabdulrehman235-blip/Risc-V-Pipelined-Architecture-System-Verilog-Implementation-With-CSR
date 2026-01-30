module processor
(
    input logic clk,
    input logic rst
);
    // Standard logic signals
    logic [31:0] pc_out;
    logic [31:0] inst;
    logic [6:0] opcode;
    logic [2:0] funct3; 
    logic [6:0] funct7;
    logic [4:0] rs1;
    logic [4:0] rs2;
    logic [4:0] rd;
    logic [31:0] rdata1;
    logic [31:0] rdata2;
    logic [31:0] wdata;
    logic rf_en;
    logic [3:0] aloop;
    logic [31:0] imm;
    logic [31:0] alu_in2;
    logic [31:0] alu_res;
    logic i_type_sel;
    logic dm_rd;
    logic dm_wr;
    logic [1:0] wb_sel;
    logic [31:0] rdata;
    
    // Flow Control Instruction Signals 
    logic [31:0] pc_next;
    logic branch_taken;
    logic [31:0] branch_jump_target;
    logic branch_res;
    logic br_en;
    logic jump_en;
    logic [2:0] br_op;

    // CSR connection signals
    logic [31:0] csr_rdata;
    logic [31:0] epc_evec_out; // Target from CSR (mtvec or mepc)
    logic epc_taken;           // High if exception or mret occurs
    logic csr_rd_en, csr_wr_en, is_mret, exception_occ;
    logic [11:0] csr_addr;
    logic [31:0] mcause_val;

    // --- PC Update Logic ---
    // Target Address Calculation for Jumps/Branches
    assign branch_jump_target = ((opcode == 7'b1100111) ? rdata1 : pc_out) + imm;

    // Decision if branch or jump is taken
    assign branch_taken = jump_en | (br_en & branch_res);
    assign csr_addr = inst[31:20];

    // Final Next PC Selection based on Diagram priorities:
    // 1. Exceptions/MRET (epc_taken) 
    // 2. Branches/Jumps (branch_taken)
    // 3. Sequential (PC + 4)
    assign pc_next = (epc_taken)    ? epc_evec_out : 
                     (branch_taken)  ? branch_jump_target : 
                                       (pc_out + 32'd4);

    // Program Counter Instance
    pc pc_inst (
        .clk(clk),
        .rst(rst),
        .pc_in(pc_next),
        .pc_out(pc_out)
    );

    // Instruction Memory Instance
    inst_mem imem_inst (
        .addr(pc_out),
        .data(inst)
    );

    // Instruction Decode Instance
    inst_dec idec_inst (
        .inst(inst),
        .opcode(opcode),
        .funct3(funct3),
        .funct7(funct7),
        .rs1(rs1),
        .rs2(rs2),
        .rd(rd)
    );

    // CSR Register File Instance
    csr_regfile csr_inst (
        .clk(clk),
        .rst_n(~rst),
        .csr_addr(csr_addr),
        .csr_wdata(rdata1),      
        .csr_wr_en(csr_wr_en),
        .csr_rd_en(csr_rd_en),
        .pc_val(pc_out),
        .exception_occ(exception_occ),
        .mcause_in(mcause_val),
        .is_mret(is_mret),
        .csr_rdata(csr_rdata),
        .epc_taken(epc_taken),   // New connection to PC Mux
        .epc_evec(epc_evec_out)      // New connection to PC Mux
    );

    // Immediate Logic
    always_comb begin
        case(opcode)
            7'b0010011, 7'b0000011, 7'b0100011, 
            7'b1100011, 7'b1101111, 7'b1100111: i_type_sel = 1'b1;
            default: i_type_sel = 1'b0;
        endcase
    end

    // Register File Instance
    reg_file rfile_inst (
        .clk(clk),
        .rf_en(rf_en),
        .rs1(rs1),
        .rs2(rs2),
        .rd(rd),
        .wdata(wdata),
        .rdata1(rdata1),
        .rdata2(rdata2)
    );
    
    // Immediate Generator Instance
    imm_gen immgen_inst (
        .inst(inst),
        .imm(imm)
    );

    // Controller Instance
    controller ctrl_inst (
        .opcode(opcode),
        .rf_en(rf_en),
        .funct3(funct3),
        .funct7(funct7),
        .inst(inst),
        .aloop(aloop),
        .dm_rd(dm_rd),
        .dm_wr(dm_wr),
        .wb_sel(wb_sel),
        .br_en(br_en),
        .jump_en(jump_en),
        .br_op(br_op),
        .csr_rd_en(csr_rd_en),
        .csr_wr_en(csr_wr_en),
        .is_mret(is_mret),
        .exception_occ(exception_occ),
        .mcause_val(mcause_val)
    );

    // ALU Input Mux
    mux2 mux_inst (
        .in0(rdata2),
        .in1(imm),
        .sel(i_type_sel),
        .out(alu_in2)
    );

    // ALU Instance
    alu alu_inst (
        .opr_a(rdata1),
        .opr_b(alu_in2),
        .aloop(aloop),
        .alu_res(alu_res),
        .br_op(br_op),
        .branch_res(branch_res)
    );

    // Data Memory Instance
    data_mem dmem_inst (
        .addr(alu_res),
        .wdata(rdata2),
        .rdata(rdata),
        .dm_rd(dm_rd),
        .dm_wr(dm_wr),
        .funct3(funct3),
        .clk(clk)
    );

    // Writeback Mux
    always_comb begin
        case(wb_sel)
            2'b00:   wdata = alu_res;
            2'b01:   wdata = rdata;
            2'b10:   wdata = pc_out + 32'd4;
            2'b11:   wdata = csr_rdata;
            default: wdata = alu_res;
        endcase
    end

endmodule