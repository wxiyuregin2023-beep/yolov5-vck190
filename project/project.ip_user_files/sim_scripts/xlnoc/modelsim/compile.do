vlib modelsim_lib/work
vlib modelsim_lib/msim

vlib modelsim_lib/msim/xilinx_vip
vlib modelsim_lib/msim/xil_defaultlib
vlib modelsim_lib/msim/noc_nps_v1_0_0

vmap xilinx_vip modelsim_lib/msim/xilinx_vip
vmap xil_defaultlib modelsim_lib/msim/xil_defaultlib
vmap noc_nps_v1_0_0 modelsim_lib/msim/noc_nps_v1_0_0

vlog -work xilinx_vip  -incr -mfcu  -sv -L noc_nps_v1_0_0  +define+USE_EXPANDED_EXPORTED_LAYER_ROM=  +define+USE_MAIN_FULL_FRAME_FIRST_LAYER= "+incdir+C:/Xilinx/Vivado/2022.2/data/xilinx_vip/include" \
"C:/Xilinx/Vivado/2022.2/data/xilinx_vip/hdl/axi4stream_vip_axi4streampc.sv" \
"C:/Xilinx/Vivado/2022.2/data/xilinx_vip/hdl/axi_vip_axi4pc.sv" \
"C:/Xilinx/Vivado/2022.2/data/xilinx_vip/hdl/xil_common_vip_pkg.sv" \
"C:/Xilinx/Vivado/2022.2/data/xilinx_vip/hdl/axi4stream_vip_pkg.sv" \
"C:/Xilinx/Vivado/2022.2/data/xilinx_vip/hdl/axi_vip_pkg.sv" \
"C:/Xilinx/Vivado/2022.2/data/xilinx_vip/hdl/axi4stream_vip_if.sv" \
"C:/Xilinx/Vivado/2022.2/data/xilinx_vip/hdl/axi_vip_if.sv" \
"C:/Xilinx/Vivado/2022.2/data/xilinx_vip/hdl/clk_vip_if.sv" \
"C:/Xilinx/Vivado/2022.2/data/xilinx_vip/hdl/rst_vip_if.sv" \

vlog -work xil_defaultlib  -incr -mfcu   +define+USE_EXPANDED_EXPORTED_LAYER_ROM=  +define+USE_MAIN_FULL_FRAME_FIRST_LAYER= "+incdir+../../../../project.gen/sim_1/bd/xlnoc/ipshared/cc08/hdl/bfm" "+incdir+C:/Xilinx/Vivado/2022.2/data/xilinx_vip/include" \
"../../../bd/xlnoc/sim/xlnoc.v" \

vlog -work noc_nps_v1_0_0  -incr -mfcu  -sv -L noc_nps_v1_0_0  +define+USE_EXPANDED_EXPORTED_LAYER_ROM=  +define+USE_MAIN_FULL_FRAME_FIRST_LAYER= "+incdir+../../../../project.gen/sim_1/bd/xlnoc/ipshared/cc08/hdl/bfm" "+incdir+C:/Xilinx/Vivado/2022.2/data/xilinx_vip/include" \
"../../../../project.gen/sim_1/bd/xlnoc/ipshared/cc08/hdl/noc_nps_v1_0_vl_rfs.sv" \

vlog -work xil_defaultlib  -incr -mfcu  -sv -L noc_nps_v1_0_0  +define+USE_EXPANDED_EXPORTED_LAYER_ROM=  +define+USE_MAIN_FULL_FRAME_FIRST_LAYER= "+incdir+../../../../project.gen/sim_1/bd/xlnoc/ipshared/cc08/hdl/bfm" "+incdir+C:/Xilinx/Vivado/2022.2/data/xilinx_vip/include" \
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

vlog -work xil_defaultlib \
"glbl.v"

