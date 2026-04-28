package cnn_npu_pkg;
  parameter int DATA_W   = 8;
  parameter int ACC_W    = 24;
  parameter int IMG_W    = 8;
  parameter int IMG_H    = 8;
  parameter int KERNEL   = 3;
  parameter int OUT_W    = IMG_W - KERNEL + 1;
  parameter int OUT_H    = IMG_H - KERNEL + 1;
  parameter int POOL_W   = OUT_W / 2;
  parameter int POOL_H   = OUT_H / 2;

  typedef logic signed [DATA_W-1:0] data_t;
  typedef logic signed [ACC_W-1:0]  acc_t;
endpackage
