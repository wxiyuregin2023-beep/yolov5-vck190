create_project -in_memory -part xcvc1902-vsva2197-2MP-e-S
set_property board_part xilinx.com:vck190:part0:3.1 [current_project]
create_bd_design probe_bd14
create_bd_cell -type ip -vlnv xilinx.com:ip:versal_cips:* CIPS_0
apply_bd_automation -rule xilinx.com:bd_rule:cips -config { board_preset {Yes} boot_config {JTAG} configure_noc {Add new AXI NoC} debug_config {Custom} design_flow {Full System} mc_type {DDR4} num_mc {1} pl_clocks {1} pl_resets {1}} [get_bd_cells CIPS_0]
set_property -dict [list CONFIG.PS_PMC_CONFIG { PS_USE_M_AXI_FPD 1 PS_USE_PMCPL_CLK0 1 PS_NUM_FABRIC_RESETS 1 }] [get_bd_cells CIPS_0]
set_property CONFIG.NUM_SI 9 [get_bd_cells axi_noc_0]
set_property CONFIG.NUM_CLKS 9 [get_bd_cells axi_noc_0]
foreach p {S00_AXI S01_AXI S02_AXI S03_AXI S04_AXI S05_AXI S06_AXI S07_AXI S08_AXI} {
  set_property CONFIG.CONNECTIONS [dict create MC_0 {read_bw {128} write_bw {128} read_avg_burst {16} write_avg_burst {16}}] [get_bd_intf_pins axi_noc_0/$p]
}
connect_bd_net [get_bd_pins CIPS_0/pl0_ref_clk] [get_bd_pins CIPS_0/m_axi_fpd_aclk]
for {set i 6} {$i <= 8} {incr i} {
  connect_bd_net [get_bd_pins CIPS_0/pl0_ref_clk] [get_bd_pins axi_noc_0/aclk$i]
}
create_bd_port -dir O -type clk pl_clk0
create_bd_port -dir O -type rst pl_resetn0
connect_bd_net [get_bd_pins CIPS_0/pl0_ref_clk] [get_bd_ports pl_clk0]
connect_bd_net [get_bd_pins CIPS_0/pl0_resetn] [get_bd_ports pl_resetn0]
set_property -dict [list CONFIG.FREQ_HZ {99999992} CONFIG.ASSOCIATED_RESET {pl_resetn0}] [get_bd_ports pl_clk0]
create_bd_intf_port -mode Slave -vlnv xilinx.com:interface:aximm_rtl:1.0 S_AXI_WGT
create_bd_intf_port -mode Slave -vlnv xilinx.com:interface:aximm_rtl:1.0 S_AXI_FMAP_RD
create_bd_intf_port -mode Slave -vlnv xilinx.com:interface:aximm_rtl:1.0 S_AXI_FMAP_WR
create_bd_intf_port -mode Master -vlnv xilinx.com:interface:aximm_rtl:1.0 M_AXI_CTRL
connect_bd_intf_net [get_bd_intf_ports S_AXI_WGT] [get_bd_intf_pins axi_noc_0/S06_AXI]
connect_bd_intf_net [get_bd_intf_ports S_AXI_FMAP_RD] [get_bd_intf_pins axi_noc_0/S07_AXI]
connect_bd_intf_net [get_bd_intf_ports S_AXI_FMAP_WR] [get_bd_intf_pins axi_noc_0/S08_AXI]
connect_bd_intf_net [get_bd_intf_pins CIPS_0/M_AXI_FPD] [get_bd_intf_ports M_AXI_CTRL]
set_property CONFIG.ASSOCIATED_BUSIF {S_AXI_WGT:S_AXI_FMAP_RD:S_AXI_FMAP_WR:M_AXI_CTRL} [get_bd_ports pl_clk0]
assign_bd_address
puts "ADDR_SEGS=[get_bd_addr_segs]"
validate_bd_design
puts "Validated"
exit
