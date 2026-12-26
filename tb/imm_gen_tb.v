module imm_gen_tb;
  reg  [31:0] instr;
  wire [31:0] imm;
  integer     errors = 0;

  imm_gen dut(instr, imm);

  task check(input [255:0] name, input [31:0] i, input [31:0] expected);
    begin
      instr = i; #1;
      if (imm !== expected) begin
        $display("FAIL %0s: instr=%h got=%h expected=%h", name, i, imm, expected);
        errors = errors + 1;
      end else
        $display("PASS %0s", name);
    end
  endtask

  initial begin
    $dumpfile("dump.vcd");
    $dumpvars;

    // I-type
    check("addi x1,x0,5",         32'h00500093, 32'h00000005);
    check("addi x1,x0,-1",        32'hFFF00093, 32'hFFFFFFFF);
    check("addi x1,x0,2047",      32'h7FF00093, 32'h000007FF);
    check("addi x1,x0,-2048",     32'h80000093, 32'hFFFFF800);
    check("lw x5,8(x2)",          32'h00812283, 32'h00000008);

    // S-type
    check("sw x5,8(x2)",          32'h00512423, 32'h00000008);
    check("sw x5,-4(x2)",         32'hFE512E23, 32'hFFFFFFFC);

    // B-type
    check("beq x1,x2,8",          32'h00208463, 32'h00000008);
    check("beq x1,x2,-8",         32'hFE208CE3, 32'hFFFFFFF8);

    // U-type
    check("lui x1,0x12345",       32'h123450B7, 32'h12345000);
    check("lui x1,0xFFFFF",       32'hFFFFF0B7, 32'hFFFFF000);
    check("auipc x1,1",           32'h00001097, 32'h00001000);

    // J-type
    check("jal x1,8",             32'h008000EF, 32'h00000008);
    check("jal x1,-8",            32'hFF9FF0EF, 32'hFFFFFFF8);

    // No immediate
    check("add x3,x1,x2 (none)",  32'h002081B3, 32'h00000000);

    if (errors == 0) $display("ALL IMM_GEN TESTS PASSED");
    else             $display("%0d IMM_GEN TEST(S) FAILED", errors);
    $finish;
  end
endmodule