# SystemVerilog CNN NPU 示例

该示例实现了一个简化 NPU 推理流水线：

1. **3x3 卷积**（`conv2d_3x3.sv`）
2. **ReLU 激活**（在 `cnn_npu_top.sv` 中组合实现）
3. **2x2 最大池化**（`maxpool2x2.sv`）

## 接口说明

`cnn_npu_top` 输入按行扫描（raster scan）送入单通道图像像素：

- `in_valid + in_pixel`: 输入图像流
- `kernel_load + kernel_idx + kernel_data`: 运行前加载 9 个卷积核参数
- `bias`: 卷积偏置

输出：

- `out_valid + out_data`: 池化后的特征图流

## 快速验证

仓库包含 `tb/tb_cnn_npu.sv` 测试平台，流程如下：

- 先加载全 1 卷积核
- 再输入一个 8x8 递增图像
- 观察输出流

> 注意：当前环境未预装仿真器（如 Verilator/Icarus），若需运行请在本地安装后执行仿真。
