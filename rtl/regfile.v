module regfile(input clk, we,
               input  [4:0]  ra1, ra2, wa,
               input  [31:0] wd,
               output [31:0] rd1, rd2);

  reg [31:0] regs [0:31];

  // Combinational reads: x0 must always read as zero
  assign rd1 = (ra1 == 5'd0) ? 32'd0 : regs[ra1];
  assign rd2 = (ra2 == 5'd0) ? 32'd0 : regs[ra2];

  // Clocked write: ignore writes to x0
  always @(posedge clk) begin
    if (we && wa != 5'd0)
      regs[wa] <= wd;
  end
endmodule