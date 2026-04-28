`timescale 1ns/1ps

module tb_cnn_npu;
  localparam int DATA_W = 8;
  localparam int ACC_W  = 24;
  localparam int IMG_W  = 8;
  localparam int IMG_H  = 8;

  logic clk;
  logic rst_n;
  logic in_valid;
  logic signed [DATA_W-1:0] in_pixel;
  logic kernel_load;
  logic [3:0] kernel_idx;
  logic signed [DATA_W-1:0] kernel_data;
  logic signed [ACC_W-1:0] bias;
  logic out_valid;
  logic signed [ACC_W-1:0] out_data;

  cnn_npu_top #(
    .DATA_W(DATA_W),
    .ACC_W(ACC_W),
    .IMG_W(IMG_W),
    .IMG_H(IMG_H)
  ) dut (
    .*
  );

  always #5 clk = ~clk;

  task load_kernel;
    integer i;
    begin
      kernel_load = 1'b1;
      for (i = 0; i < 9; i++) begin
        kernel_idx  = i[3:0];
        kernel_data = 1;
        @(posedge clk);
      end
      kernel_load = 1'b0;
    end
  endtask

  task send_image;
    integer r, c;
    begin
      in_valid = 1'b1;
      for (r = 0; r < IMG_H; r++) begin
        for (c = 0; c < IMG_W; c++) begin
          in_pixel = r * IMG_W + c;
          @(posedge clk);
        end
      end
      in_valid = 1'b0;
      in_pixel = '0;
    end
  endtask

  always_ff @(posedge clk) begin
    if (out_valid) $display("%0t out=%0d", $time, out_data);
  end

  initial begin
    clk = 0;
    rst_n = 0;
    in_valid = 0;
    in_pixel = 0;
    kernel_load = 0;
    kernel_idx = 0;
    kernel_data = 0;
    bias = 0;

    repeat (3) @(posedge clk);
    rst_n = 1;

    load_kernel();
    send_image();

    repeat (40) @(posedge clk);
    $finish;
  end
endmodule
