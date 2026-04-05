create_project -in_memory -part xcvc1902-vsva2197-2MP-e-S
set_property board_part xilinx.com:vck190:part0:3.1 [current_project]
create_bd_design probe_bd15
create_bd_cell -type ip -vlnv xilinx.com:ip:versal_cips:* CIPS_0
apply_bd_automation -rule xilinx.com:bd_rule:cips -config { board_preset {Yes} boot_config {JTAG} configure_noc {Add new AXI NoC} debug_config {Custom} design_flow {Full System} mc_type {DDR4} num_mc {1} pl_clocks {1} pl_resets {1}} [get_bd_cells CIPS_0]
puts "NUM_MC=[get_property CONFIG.NUM_MC [get_bd_cells axi_noc_0]]"
puts "CTRLTYPE=[get_property CONFIG.CONTROLLERTYPE [get_bd_cells axi_noc_0]]"
puts "MC_REGION0=[get_property CONFIG.MC_CHAN_REGION0 [get_bd_cells axi_noc_0]]"
puts "MC_CONFIG=[get_property CONFIG.MC0_CONFIG_NUM [get_bd_cells axi_noc_0]]"
puts "BOARD_IF=[get_property CONFIG.CH0_DDR4_0_BOARD_INTERFACE [get_bd_cells axi_noc_0]]"
puts "LIST=[list_property [get_bd_cells axi_noc_0] CONFIG.MC*]"
exit
