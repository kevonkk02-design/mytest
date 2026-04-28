module conv2d_3x3 #(
  parameter int DATA_W = 8,
  parameter int ACC_W  = 24,
  parameter int IMG_W  = 8,
  parameter int IMG_H  = 8
) (
  input  logic                         clk,
  input  logic                         rst_n,
  input  logic                         in_valid,
  input  logic signed [DATA_W-1:0]     in_pixel,
  input  logic                         kernel_load,
  input  logic [3:0]                   kernel_idx,
  input  logic signed [DATA_W-1:0]     kernel_data,
  input  logic signed [ACC_W-1:0]      bias,
  output logic                         out_valid,
  output logic signed [ACC_W-1:0]      out_data
);
  logic signed [DATA_W-1:0] line0 [0:IMG_W-1];
  logic signed [DATA_W-1:0] line1 [0:IMG_W-1];
  logic signed [DATA_W-1:0] line2 [0:IMG_W-1];
  logic signed [DATA_W-1:0] w [0:8];

  integer r, c;
  logic [$clog2(IMG_W):0] x;
  logic [$clog2(IMG_H):0] y;
  logic signed [ACC_W-1:0] sum;

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      for (r = 0; r < IMG_W; r++) begin
        line0[r] <= '0;
        line1[r] <= '0;
        line2[r] <= '0;
      end
      for (r = 0; r < 9; r++) begin
        w[r] <= '0;
      end
      x <= '0;
      y <= '0;
      out_valid <= 1'b0;
      out_data <= '0;
    end else begin
      out_valid <= 1'b0;

      if (kernel_load) begin
        w[kernel_idx] <= kernel_data;
      end

      if (in_valid) begin
        line2[x] <= in_pixel;

        if (x == IMG_W-1) begin
          x <= '0;
          if (y != IMG_H-1) y <= y + 1'b1;

          for (c = 0; c < IMG_W; c++) begin
            line0[c] <= line1[c];
            line1[c] <= line2[c];
          end
        end else begin
          x <= x + 1'b1;
        end

        if ((y >= 2) && (x >= 2)) begin
          sum = bias
                + line0[x-2] * w[0] + line0[x-1] * w[1] + line0[x] * w[2]
                + line1[x-2] * w[3] + line1[x-1] * w[4] + line1[x] * w[5]
                + line2[x-2] * w[6] + line2[x-1] * w[7] + in_pixel  * w[8];
          out_data <= sum;
          out_valid <= 1'b1;
        end
      end
    end
  end
endmodule
