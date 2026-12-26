module regfile_tb;
  reg         clk = 0, we = 0;
  reg  [4:0]  ra1 = 0, ra2 = 0, wa = 0;
  reg  [31:0] wd = 0;
  wire [31:0] rd1, rd2;
  integer     errors = 0, i;

  regfile dut(clk, we, ra1, ra2, wa, wd, rd1, rd2);
  always #5 clk = ~clk;

  // Set the inputs at a falling edge; the next rising edge captures them
  task write_reg(input [4:0] addr, input [31:0] data);
    begin
      @(negedge clk); wa = addr; wd = data; we = 1;
      @(negedge clk); we = 0;
    end
  endtask

  task check_read(input [255:0] name, input [4:0] r1, r2,
                  input [31:0] e1, e2);
    begin
      ra1 = r1; ra2 = r2; #1;
      if (rd1 !== e1 || rd2 !== e2) begin
        $display("FAIL %0s: rd1=%h (exp %h) rd2=%h (exp %h)", name, rd1, e1, rd2, e2);
        errors = errors + 1;
      end else
        $display("PASS %0s", name);
    end
  endtask

  initial begin
    $dumpfile("dump.vcd");
    $dumpvars;

    write_reg(5'd5,  32'hDEADBEEF);
    write_reg(5'd10, 32'h12345678);
    check_read("two ports at once", 5'd5, 5'd10, 32'hDEADBEEF, 32'h12345678);
    check_read("same reg on both ports", 5'd5, 5'd5, 32'hDEADBEEF, 32'hDEADBEEF);

    write_reg(5'd0, 32'hFFFFFFFF);
    check_read("x0 ignores writes", 5'd0, 5'd0, 32'd0, 32'd0);

    write_reg(5'd7, 32'h11111111);
    @(negedge clk); wa = 5'd7; wd = 32'h22222222; we = 0;   // write enable OFF
    @(negedge clk);
    check_read("no write when we=0", 5'd7, 5'd7, 32'h11111111, 32'h11111111);

    write_reg(5'd5, 32'd1);
    check_read("overwrite", 5'd5, 5'd10, 32'd1, 32'h12345678);

    for (i = 1; i < 32; i = i + 1) write_reg(i[4:0], i * 32'h01010101);
    for (i = 1; i < 32; i = i + 1)
      check_read("all 31 registers", i[4:0], i[4:0], i * 32'h01010101, i * 32'h01010101);

    if (errors == 0) $display("ALL REGFILE TESTS PASSED");
    else             $display("%0d REGFILE TEST(S) FAILED", errors);
    $finish;
  end
endmodule