-makelib xcelium_lib/xilinx_vip -sv \
  "C:/Xilinx/Vivado/2022.2/data/xilinx_vip/hdl/axi4stream_vip_axi4streampc.sv" \
  "C:/Xilinx/Vivado/2022.2/data/xilinx_vip/hdl/axi_vip_axi4pc.sv" \
  "C:/Xilinx/Vivado/2022.2/data/xilinx_vip/hdl/xil_common_vip_pkg.sv" \
  "C:/Xilinx/Vivado/2022.2/data/xilinx_vip/hdl/axi4stream_vip_pkg.sv" \
  "C:/Xilinx/Vivado/2022.2/data/xilinx_vip/hdl/axi_vip_pkg.sv" \
  "C:/Xilinx/Vivado/2022.2/data/xilinx_vip/hdl/axi4stream_vip_if.sv" \
  "C:/Xilinx/Vivado/2022.2/data/xilinx_vip/hdl/axi_vip_if.sv" \
  "C:/Xilinx/Vivado/2022.2/data/xilinx_vip/hdl/clk_vip_if.sv" \
  "C:/Xilinx/Vivado/2022.2/data/xilinx_vip/hdl/rst_vip_if.sv" \
-endlib
-makelib xcelium_lib/xil_defaultlib \
  "../../../bd/xlnoc/sim/xlnoc.v" \
-endlib
-makelib xcelium_lib/noc_nps_v1_0_0 -sv \
  "../../../../project.gen/sim_1/bd/xlnoc/ipshared/cc08/hdl/noc_nps_v1_0_vl_rfs.sv" \
-endlib
-makelib xcelium_lib/xil_defaultlib -sv \
  "../../../bd/xlnoc/ip/xlnoc_nps_0_0/hdl/bfm/xlnoc_nps_0_0_top.sv" \
  "../../../bd/xlnoc/ip/xlnoc_nps_0_0/hdl/bfm/xlnoc_nps_0_0.sv" \
  "../../../bd/xlnoc/ip/xlnoc_nps_1_0/hdl/bfm/xlnoc_nps_1_0_top.sv" \
  "../../../bd/xlnoc/ip/xlnoc_nps_1_0/hdl/bfm/xlnoc_nps_1_0.sv" \
  "../../../bd/xlnoc/ip/xlnoc_nps_2_0/hdl/bfm/xlnoc_nps_2_0_top.sv" \
  "../../../bd/xlnoc/ip/xlnoc_nps_2_0/hdl/bfm/xlnoc_nps_2_0.sv" \
  "../../../bd/xlnoc/ip/xlnoc_nps_3_0/hdl/bfm/xlnoc_nps_3_0_top.sv" \
  "../../../bd/xlnoc/ip/xlnoc_nps_3_0/hdl/bfm/xlnoc_nps_3_0.sv" \
  "../../../bd/xlnoc/ip/xlnoc_nps_4_0/hdl/bfm/xlnoc_nps_4_0_top.sv" \
  "../../../bd/xlnoc/ip/xlnoc_nps_4_0/hdl/bfm/xlnoc_nps_4_0.sv" \
  "../../../bd/xlnoc/ip/xlnoc_nps_5_0/hdl/bfm/xlnoc_nps_5_0_top.sv" \
  "../../../bd/xlnoc/ip/xlnoc_nps_5_0/hdl/bfm/xlnoc_nps_5_0.sv" \
  "../../../bd/xlnoc/ip/xlnoc_nps_6_0/hdl/bfm/xlnoc_nps_6_0_top.sv" \
  "../../../bd/xlnoc/ip/xlnoc_nps_6_0/hdl/bfm/xlnoc_nps_6_0.sv" \
  "../../../bd/xlnoc/ip/xlnoc_nps_7_0/hdl/bfm/xlnoc_nps_7_0_top.sv" \
  "../../../bd/xlnoc/ip/xlnoc_nps_7_0/hdl/bfm/xlnoc_nps_7_0.sv" \
-endlib
-makelib xcelium_lib/xil_defaultlib \
  glbl.v
-endlib

