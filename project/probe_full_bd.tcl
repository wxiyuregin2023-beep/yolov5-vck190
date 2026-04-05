create_project -in_memory -part xcvc1902-vsva2197-2MP-e-S
set_property board_part xilinx.com:vck190:part0:3.1 [current_project]
create_bd_design probe_bd6
create_bd_cell -type ip -vlnv xilinx.com:ip:versal_cips:* CIPS_0
apply_bd_automation -rule xilinx.com:bd_rule:cips -config { board_preset {Yes} boot_config {JTAG} configure_noc {Add new AXI NoC} debug_config {Custom} design_flow {Full System} mc_type {DDR4} num_mc {1} pl_clocks {1} pl_resets {1}} [get_bd_cells CIPS_0]
set_property -dict [list CONFIG.PS_PMC_CONFIG { PS_USE_M_AXI_FPD 1 PS_USE_PMCPL_CLK0 1 PS_NUM_FABRIC_RESETS 1 }] [get_bd_cells CIPS_0]
set_property CONFIG.NUM_SI 9 [get_bd_cells axi_noc_0]
set_property CONFIG.NUM_CLKS 9 [get_bd_cells axi_noc_0]
for {set i 6} {$i <= 8} {incr i} {
  connect_bd_net [get_bd_pins CIPS_0/pl0_ref_clk] [get_bd_pins axi_noc_0/aclk$i]
}
set p0 [make_bd_intf_pins_external [get_bd_intf_pins axi_noc_0/S06_AXI]]
set p1 [make_bd_intf_pins_external [get_bd_intf_pins axi_noc_0/S07_AXI]]
set p2 [make_bd_intf_pins_external [get_bd_intf_pins axi_noc_0/S08_AXI]]
set p3 [make_bd_intf_pins_external [get_bd_intf_pins CIPS_0/M_AXI_FPD]]
set c0 [make_bd_pins_external [get_bd_pins CIPS_0/pl0_ref_clk]]
set r0 [make_bd_pins_external [get_bd_pins CIPS_0/pl0_resetn]]
set_property name S_AXI_WGT [get_bd_intf_ports S06_AXI_0]
set_property name S_AXI_FMAP_RD [get_bd_intf_ports S07_AXI_0]
set_property name S_AXI_FMAP_WR [get_bd_intf_ports S08_AXI_0]
set_property name M_AXI_CTRL [get_bd_intf_ports M_AXI_FPD_0]
set_property name pl_clk0 [get_bd_ports pl0_ref_clk_0]
set_property name pl_resetn0 [get_bd_ports pl0_resetn_0]
set_property -dict [list CONFIG.ASSOCIATED_BUSIF {S_AXI_WGT:S_AXI_FMAP_RD:S_AXI_FMAP_WR:M_AXI_CTRL} CONFIG.ASSOCIATED_RESET {pl_resetn0}] [get_bd_ports pl_clk0]
validate_bd_design
puts "INTF_PORTS=[get_bd_intf_ports]"
puts "PORTS=[get_bd_ports]"
save_bd_design
exit
