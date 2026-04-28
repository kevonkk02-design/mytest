module maxpool2x2 #(
  parameter int DATA_W = 24,
  parameter int IN_W   = 6
) (
  input  logic                       clk,
  input  logic                       rst_n,
  input  logic                       in_valid,
  input  logic signed [DATA_W-1:0]   in_data,
  output logic                       out_valid,
  output logic signed [DATA_W-1:0]   out_data
);
  logic signed [DATA_W-1:0] row_buf [0:IN_W-1];
  logic [$clog2(IN_W):0] x;
  logic y_odd;
  logic signed [DATA_W-1:0] m0, m1;
  integer i;

  function automatic logic signed [DATA_W-1:0] max2(
    input logic signed [DATA_W-1:0] a,
    input logic signed [DATA_W-1:0] b
  );
    if (a > b) max2 = a;
    else       max2 = b;
  endfunction

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      for (i = 0; i < IN_W; i++) row_buf[i] <= '0;
      x <= '0;
      y_odd <= 1'b0;
      out_valid <= 1'b0;
      out_data <= '0;
    end else begin
      out_valid <= 1'b0;
      if (in_valid) begin
        if (!y_odd) begin
          row_buf[x] <= in_data;
        end else if (x[0]) begin
          m0 = max2(row_buf[x-1], row_buf[x]);
          m1 = max2(in_data, row_buf[x]);
          out_data <= max2(m0, m1);
          out_valid <= 1'b1;
        end

        if (x == IN_W-1) begin
          x <= '0;
          y_odd <= ~y_odd;
        end else begin
          x <= x + 1'b1;
        end
      end
    end
  end
endmodule
