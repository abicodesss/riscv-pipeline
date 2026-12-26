module alu_tb;
  reg  [31:0] a, b;
  reg  [3:0]  ctrl;
  wire [31:0] result;
  wire        zero;
  integer     errors = 0;

  alu dut(a, b, ctrl, result, zero);

  // Waits 10 time units, then compares the ALU outputs with what we expect
  task check(input [127:0] name, input [31:0] exp_result, input exp_zero);
    begin
      #10;
      if (result !== exp_result || zero !== exp_zero) begin
        $display("FAIL %0s: a=%h b=%h got=%h zero=%b, expected=%h zero=%b",
                 name, a, b, result, zero, exp_result, exp_zero);
        errors = errors + 1;
      end else
        $display("PASS %0s", name);
    end
  endtask

  initial begin
    $dumpfile("dump.vcd");
    $dumpvars;

    a = 32'd10; b = 32'd3;
    ctrl = 4'b0000; check("add",          32'd13,       1'b0);
    ctrl = 4'b0001; check("sub",          32'd7,        1'b0);
    ctrl = 4'b0010; check("and 10&3",     32'd2,        1'b0);
    ctrl = 4'b0011; check("or 10|3",      32'd11,       1'b0);
    ctrl = 4'b0100; check("xor 10^3",     32'd9,        1'b0);
    ctrl = 4'b0101; check("slt 10<3",     32'd0,        1'b1);

    a = 32'd3; b = 32'd10;
    ctrl = 4'b0001; check("sub negative", 32'hFFFFFFF9, 1'b0);
    ctrl = 4'b0101; check("slt 3<10",     32'd1,        1'b0);

    a = 32'd5; b = 32'd5;
    ctrl = 4'b0001; check("sub equal",    32'd0,        1'b1);

    a = 32'hFFFFFFFF; b = 32'd1;
    ctrl = 4'b0000; check("add wraps",    32'd0,        1'b1);
    ctrl = 4'b0101; check("slt -1<1",     32'd1,        1'b0);

    a = 32'd1; b = 32'd31;
    ctrl = 4'b0110; check("sll by 31",    32'h80000000, 1'b0);
    a = 32'h80000000; b = 32'd31;
    ctrl = 4'b0111; check("srl by 31",    32'd1,        1'b0);

    a = 32'd5; b = 32'd0;
    ctrl = 4'b0110; check("sll by 0",     32'd5,        1'b0);
    b = 32'd32;
    ctrl = 4'b0110; check("sll b=32 uses low 5 bits", 32'd5, 1'b0);

    if (errors == 0) $display("ALL ALU TESTS PASSED");
    else             $display("%0d ALU TEST(S) FAILED", errors);
    $finish;
  end
endmodule