module cnn_npu_top #(
  parameter int DATA_W = 8,
  parameter int ACC_W  = 24,
  parameter int IMG_W  = 8,
  parameter int IMG_H  = 8
) (
  input  logic                       clk,
  input  logic                       rst_n,
  input  logic                       in_valid,
  input  logic signed [DATA_W-1:0]   in_pixel,
  input  logic                       kernel_load,
  input  logic [3:0]                 kernel_idx,
  input  logic signed [DATA_W-1:0]   kernel_data,
  input  logic signed [ACC_W-1:0]    bias,
  output logic                       out_valid,
  output logic signed [ACC_W-1:0]    out_data
);
  localparam int CONV_W = IMG_W - 2;

  logic conv_valid;
  logic signed [ACC_W-1:0] conv_data;
  logic signed [ACC_W-1:0] relu_data;

  conv2d_3x3 #(
    .DATA_W(DATA_W),
    .ACC_W(ACC_W),
    .IMG_W(IMG_W),
    .IMG_H(IMG_H)
  ) u_conv (
    .clk,
    .rst_n,
    .in_valid,
    .in_pixel,
    .kernel_load,
    .kernel_idx,
    .kernel_data,
    .bias,
    .out_valid(conv_valid),
    .out_data(conv_data)
  );

  always_comb begin
    relu_data = (conv_data < 0) ? '0 : conv_data;
  end

  maxpool2x2 #(
    .DATA_W(ACC_W),
    .IN_W(CONV_W)
  ) u_pool (
    .clk,
    .rst_n,
    .in_valid(conv_valid),
    .in_data(relu_data),
    .out_valid,
    .out_data
  );
endmodule
