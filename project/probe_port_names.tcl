create_project -in_memory -part xcvc1902-vsva2197-2MP-e-S
set_property board_part xilinx.com:vck190:part0:3.1 [current_project]
create_bd_design probe_bd7
create_bd_cell -type ip -vlnv xilinx.com:ip:versal_cips:* CIPS_0
apply_bd_automation -rule xilinx.com:bd_rule:cips -config { board_preset {Yes} boot_config {JTAG} configure_noc {Add new AXI NoC} debug_config {Custom} design_flow {Full System} mc_type {DDR4} num_mc {1} pl_clocks {1} pl_resets {1}} [get_bd_cells CIPS_0]
set_property -dict [list CONFIG.PS_PMC_CONFIG { PS_USE_M_AXI_FPD 1 PS_USE_PMCPL_CLK0 1 PS_NUM_FABRIC_RESETS 1 }] [get_bd_cells CIPS_0]
make_bd_pins_external [get_bd_pins CIPS_0/pl0_ref_clk]
make_bd_pins_external [get_bd_pins CIPS_0/pl0_resetn]
puts "PORTS=[get_bd_ports]"
exit
