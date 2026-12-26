module alu(input  [31:0] a, b,
           input  [3:0]  ctrl,
           output reg [31:0] result,
           output zero);

  always @(*) begin
    case (ctrl)
      4'b0000: result = ___;   // add
      4'b0001: result = ___;   // subtract
      4'b0010: result = ___;   // AND
      4'b0011: result = ___;   // OR
      4'b0100: result = ___;   // XOR
      4'b0101: result = ___;   // set-less-than (signed)
      4'b0110: result = ___;   // shift left
      4'b0111: result = ___;   // shift right logical
      default: result = 32'd0;
    endcase
  end

  assign zero = ___;
endmodule