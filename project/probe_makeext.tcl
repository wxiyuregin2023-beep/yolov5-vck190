create_project -in_memory -part xcvc1902-vsva2197-2MP-e-S
set_property board_part xilinx.com:vck190:part0:3.1 [current_project]
create_bd_design probe_bd9
create_bd_cell -type ip -vlnv xilinx.com:ip:versal_cips:* CIPS_0
apply_bd_automation -rule xilinx.com:bd_rule:cips -config { board_preset {Yes} boot_config {JTAG} configure_noc {Add new AXI NoC} debug_config {Custom} design_flow {Full System} mc_type {DDR4} num_mc {1} pl_clocks {1} pl_resets {1}} [get_bd_cells CIPS_0]
set_property CONFIG.NUM_SI 7 [get_bd_cells axi_noc_0]
set_property CONFIG.NUM_CLKS 7 [get_bd_cells axi_noc_0]
connect_bd_net [get_bd_pins CIPS_0/pl0_ref_clk] [get_bd_pins axi_noc_0/aclk6]
puts "before=[get_bd_intf_ports]"
set ret [make_bd_intf_pins_external [get_bd_intf_pins axi_noc_0/S06_AXI]]
puts "ret=$ret"
puts "after=[get_bd_intf_ports]"
exit
