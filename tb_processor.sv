module tb_processor();
    logic clk;
    logic rst;

    processor dut
    (
        .clk(clk),
        .rst(rst)
     );

    // Clock Generator
    initial
    begin
        clk=0;
        forever
        begin
            #5 clk = ~clk;
        end
    end

    //reset generator
    initial
    begin
        rst = 1;
        #10;
        rst = 0;
        #60;
        $display("=== Load/Store Test Verification ===");
        $display("x1 (base addr) = %h", dut.rfile_inst.reg_mem[1]);
        $display("x2 (store data) = %h", dut.rfile_inst.reg_mem[2]);
        $display("x3 (load result) = %h", dut.rfile_inst.reg_mem[3]);
        $display("Memory[14] = %h", dut.dmem_inst.data_mem[14]);
        if (dut.rfile_inst.reg_mem[3] == 32'h000000AA && dut.dmem_inst.data_mem[14] == 32'h000000AA)
            $display("SUCCESS: Load/Store working!");
        else
            $display("FAIL: x3=%h (expect AA), mem[14]=%h (expect AA)", dut.rfile_inst.reg_mem[3], dut.dmem_inst.data_mem[14]);
        #50;
        $finish;
    end

// add x3, x4, x2
// 00000000001000100000000110110011
// sub x3, x4, x2
// 01000000001000100000000110110011

// initializing memory
initial
begin
   $readmemb("instruction_memory", dut.imem_inst.mem);
    $readmemb("register_file", dut.rfile_inst.reg_mem);
end

// initial
// begin
//     $readmemb("register_file", dut.reg_file_inst.reg_mem);
// end
//dumping output
initial
begin
    $dumpfile("processor.vcd");
    $dumpvars(0,tb_processor);
end
endmodule