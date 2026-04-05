# 项目阶段总结

## 1. 当前项目目标

本项目面向 VCK190 开发板，目标是将 `yolov5s-voc-mpq.pt` 部署到 FPGA 上，并建立一条以 DDR4 为后端存储、PL 侧仅保留少量 working set 的全帧 streaming 计算路径。

当前阶段的核心目标已经收敛为：

- 以 [vck190_yolov5_top.sv](C:/Users/LOCC/Desktop/yolov5/fpga/vck190_yolov5_top.sv) 为唯一主入口
- 通过 PL -> AXI4 -> NoC -> DDR4 完成权重和特征图访问
- 在首层 `model.1.conv` 上验证全帧 streaming 卷积链路
- 确认首层在顶层 behavioral simulation 中能够真正启动、出数、并开始写回 DDR4

## 2. 当前保留下来的主线文件

目前 `fpga` 目录已经清理到只保留主线 RTL、顶层 testbench 和阶段总结文档。

当前主线文件如下：

- [vck190_yolov5_top.sv](C:/Users/LOCC/Desktop/yolov5/fpga/vck190_yolov5_top.sv)
- [tb_vck190_yolov5.sv](C:/Users/LOCC/Desktop/yolov5/fpga/tb_vck190_yolov5.sv)
- [host_control.sv](C:/Users/LOCC/Desktop/yolov5/fpga/host_control.sv)
- [graph_scheduler.sv](C:/Users/LOCC/Desktop/yolov5/fpga/graph_scheduler.sv)
- [feature_map_pool.sv](C:/Users/LOCC/Desktop/yolov5/fpga/feature_map_pool.sv)
- [weight_reader.sv](C:/Users/LOCC/Desktop/yolov5/fpga/weight_reader.sv)
- [axi4_noc_master.sv](C:/Users/LOCC/Desktop/yolov5/fpga/axi4_noc_master.sv)
- [conv.sv](C:/Users/LOCC/Desktop/yolov5/fpga/conv.sv)
- [conv6.sv](C:/Users/LOCC/Desktop/yolov5/fpga/conv6.sv)
- [conv6_mac_core.sv](C:/Users/LOCC/Desktop/yolov5/fpga/conv6_mac_core.sv)
- [conv6_win.sv](C:/Users/LOCC/Desktop/yolov5/fpga/conv6_win.sv)
- [conv_mac_core.sv](C:/Users/LOCC/Desktop/yolov5/fpga/conv_mac_core.sv)
- [conv_win.sv](C:/Users/LOCC/Desktop/yolov5/fpga/conv_win.sv)
- [frame_stream6_window_gen.sv](C:/Users/LOCC/Desktop/yolov5/fpga/frame_stream6_window_gen.sv)
- [frame_conv6_first_layer.sv](C:/Users/LOCC/Desktop/yolov5/fpga/frame_conv6_first_layer.sv)
- [ddr4_axi_sim.sv](C:/Users/LOCC/Desktop/yolov5/fpga/ddr4_axi_sim.sv)
- [yolo_fpga_pkg.sv](C:/Users/LOCC/Desktop/yolov5/fpga/yolo_fpga_pkg.sv)

说明：

- 当前没有再保留旧的单层独立 compare 路线文件。
- 当前也没有保留旧的根目录辅助 Tcl、Python compare/export 文档脚本。
- [project.xpr](C:/Users/LOCC/Desktop/yolov5/fpga/project/project.xpr) 当前引用链没有被改动。

## 3. 当前顶层数据通路

现阶段验证的主线数据通路如下：

1. `tb_vck190_yolov5` 负责 preload 输入图像和首层权重/参数到 DDR4 模型
2. `graph_scheduler` 和 `host_control` 发起首层任务
3. `feature_map_pool` 以 frame-stream 方式逐行从 DDR4 读取输入特征图
4. `conv` 在 `kernel=6` 且 `frame_stream_enable=1` 时切到首层 streaming 路径
5. `frame_stream6_window_gen` 仅保留 line buffer 和当前窗口
6. `conv6_mac_core` 产生首层卷积原始输出
7. `feature_map_pool` 对输出进行量化打包，并继续通过 AXI4/NoC 写回 DDR4

这条路径已经符合当前设计原则：

- 特征图不在 PL 端完整常驻
- PL 端只保留 line buffer、window 和短时写回缓存
- DDR4 参与输入读取、权重读取、输出写回

## 4. 本阶段已经确认的结果

针对 `model.1.conv`，顶层 behavioral simulation 已经确认以下关键里程碑：

- DDR preload 可以完成
- 顶层 `start` 可以在 preload 后正常拉起
- 首层 feature map load 可以启动并完成
- 首层 weight load 可以启动并完成
- `weight_tile` 已确认不是全零
- 首个输入像素握手已经发生
- 首个 6x6 有效窗口已经产生
- 首个 `conv_valid` 已经产生
- 首个写回 beat 已经产生
- 首层输出字节数已经开始持续累积

已观察到的关键时间点：

- `176482 ns`：首个有效窗口
- `176486 ns`：首个 `conv_valid`
- `176498 ns`：首个写回 beat
- `219166 ns`：首个 1024 beats 输出进度里程碑

这说明当前顶层链路已经不再卡在“读不到输入”或“卷积不出数”这两个阶段。

## 5. 本阶段已经修复的问题

本阶段已经完成的关键修复包括：

- 修正首层 full-frame 模式选择逻辑，避免依赖缺失字段导致首层走错路径
- 在 [tb_vck190_yolov5.sv](C:/Users/LOCC/Desktop/yolov5/fpga/tb_vck190_yolov5.sv) 中补齐 milestone、watchdog 和首层输出采集监测
- 修正首层输出采集位置，使其挂到本地 stream 写回路径上，而不是错误地盯住下游观测点
- 在 [feature_map_pool.sv](C:/Users/LOCC/Desktop/yolov5/fpga/feature_map_pool.sv) 中增强首层 stream 写回缓冲，消除了先前的 `frame writer overflow`

## 6. 当前仍未完成的事项

虽然链路已经启动并稳定出数，但本阶段还没有完成以下闭环：

- 首层 full-frame 仿真完整跑到结束
- 完整首层输出文件全部落盘
- 与 PyTorch 整数输出逐点 compare 最终通过

当前主要瓶颈已经不是功能逻辑早停，而是：

- 带 NoC + DDR4 模型的顶层 behavioral simulation 非常慢
- 外部运行时限会在整帧完全跑完前中断仿真

## 7. 当前版本的结论

可以把当前阶段的结论概括为：

- 顶层路线已经统一到 [vck190_yolov5_top.sv](C:/Users/LOCC/Desktop/yolov5/fpga/vck190_yolov5_top.sv)
- 首层 full-frame streaming 路径已经被真正打通
- DDR4 已经真实参与输入、权重、输出三类访问
- PL 侧 working set 控制思路已经成立
- 当前距离“首层完整对齐 PyTorch”还差最后一段长时间顶层仿真和最终 compare

## 8. 下一阶段建议

下一阶段建议继续沿当前主线推进，不再回退到旧的单层独立实验路线。

建议顺序如下：

1. 在现有顶层 testbench 基础上继续跑更长的稳定仿真窗口
2. 完整采集首层 `conv_00` 全帧输出
3. 恢复或补一个最小 compare 工具链，只用于首层最终逐点校验
4. 首层闭环后，再向后扩展到 `model.2.conv` 和后续层

## 9. 约束说明

当前阶段整理和修复过程中，有一条约束始终保持不变：

- 没有修改 block design 代码
- 没有修改 [project.xpr](C:/Users/LOCC/Desktop/yolov5/fpga/project/project.xpr) 当前引用链

后续工作建议继续遵守这条约束。
