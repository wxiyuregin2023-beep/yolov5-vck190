create_project -in_memory -part xcvc1902-vsva2197-2MP-e-S
set_property board_part xilinx.com:vck190:part0:3.1 [current_project]
create_bd_design probe_bd23
create_bd_cell -type ip -vlnv xilinx.com:ip:versal_cips:* CIPS_0
apply_bd_automation -rule xilinx.com:bd_rule:cips -config { board_preset {Yes} boot_config {JTAG} configure_noc {Add new AXI NoC} debug_config {Custom} design_flow {Full System} mc_type {None} num_mc {1} pl_clocks {1} pl_resets {1}} [get_bd_cells CIPS_0]
set_property -dict [list CONFIG.PS_PMC_CONFIG { PS_USE_M_AXI_FPD 1 PS_USE_PMCPL_CLK0 1 PS_NUM_FABRIC_RESETS 1 PS_USE_FPD_CCI_NOC 1 PS_USE_NOC_LPD_AXI0 1 PMC_USE_PMC_NOC_AXI0 1}] [get_bd_cells CIPS_0]
create_bd_cell -type ip -vlnv xilinx.com:ip:axi_noc:1.0 axi_noc_0
set_property -dict [list \
  CONFIG.NUM_SI {9} CONFIG.NUM_MI {0} CONFIG.NUM_CLKS {9} \
  CONFIG.CONTROLLERTYPE {DDR4_SDRAM} CONFIG.NUM_MC {1} CONFIG.NUM_MCP {1} \
  CONFIG.MC_BOARD_INTRF_EN {true} CONFIG.MC0_CONFIG_NUM {config17} \
  CONFIG.CH0_DDR4_0_BOARD_INTERFACE {ddr4_dimm1} \
  CONFIG.sys_clk0_BOARD_INTERFACE {ddr4_dimm1_sma_clk} \
  CONFIG.MC_INPUT_FREQUENCY0 {200.000} CONFIG.MC_INPUTCLK0_PERIOD {5000} \
  CONFIG.MC_MEMORY_DEVICETYPE {UDIMMs} CONFIG.MC_MEMORY_SPEEDGRADE {DDR4-3200AA(22-22-22)} \
] [get_bd_cells axi_noc_0]
apply_bd_automation -rule xilinx.com:bd_rule:board -config { Board_Interface {ddr4_dimm1 ( DDR4 DIMM1 ) } Manual_Source {Auto}} [get_bd_intf_pins axi_noc_0/CH0_DDR4_0]
apply_bd_automation -rule xilinx.com:bd_rule:board -config { Board_Interface {ddr4_dimm1_sma_clk ( DDR4 DIMM1 SMA Clock ) } Manual_Source {Auto}} [get_bd_intf_pins axi_noc_0/sys_clk0]
foreach idx {0 1 2 3} {
  set_property CONFIG.CATEGORY {ps_cci} [get_bd_intf_pins axi_noc_0/S0${idx}_AXI]
}
set_property CONFIG.CATEGORY {ps_rpu} [get_bd_intf_pins axi_noc_0/S04_AXI]
set_property CONFIG.CATEGORY {ps_pmc} [get_bd_intf_pins axi_noc_0/S05_AXI]
set_property CONFIG.ASSOCIATED_BUSIF S00_AXI [get_bd_pins axi_noc_0/aclk0]
set_property CONFIG.ASSOCIATED_BUSIF S01_AXI [get_bd_pins axi_noc_0/aclk1]
set_property CONFIG.ASSOCIATED_BUSIF S02_AXI [get_bd_pins axi_noc_0/aclk2]
set_property CONFIG.ASSOCIATED_BUSIF S03_AXI [get_bd_pins axi_noc_0/aclk3]
set_property CONFIG.ASSOCIATED_BUSIF S04_AXI [get_bd_pins axi_noc_0/aclk4]
set_property CONFIG.ASSOCIATED_BUSIF S05_AXI [get_bd_pins axi_noc_0/aclk5]
set_property CONFIG.ASSOCIATED_BUSIF S06_AXI [get_bd_pins axi_noc_0/aclk6]
set_property CONFIG.ASSOCIATED_BUSIF S07_AXI [get_bd_pins axi_noc_0/aclk7]
set_property CONFIG.ASSOCIATED_BUSIF S08_AXI [get_bd_pins axi_noc_0/aclk8]
foreach p {S00_AXI S01_AXI S02_AXI S03_AXI S04_AXI S05_AXI S06_AXI S07_AXI S08_AXI} {
  set_property CONFIG.CONNECTIONS [dict create MC_0 {read_bw {128} write_bw {128} read_avg_burst {16} write_avg_burst {16}}] [get_bd_intf_pins axi_noc_0/$p]
}
connect_bd_intf_net [get_bd_intf_pins CIPS_0/FPD_CCI_NOC_0] [get_bd_intf_pins axi_noc_0/S00_AXI]
connect_bd_intf_net [get_bd_intf_pins CIPS_0/FPD_CCI_NOC_1] [get_bd_intf_pins axi_noc_0/S01_AXI]
connect_bd_intf_net [get_bd_intf_pins CIPS_0/FPD_CCI_NOC_2] [get_bd_intf_pins axi_noc_0/S02_AXI]
connect_bd_intf_net [get_bd_intf_pins CIPS_0/FPD_CCI_NOC_3] [get_bd_intf_pins axi_noc_0/S03_AXI]
connect_bd_intf_net [get_bd_intf_pins CIPS_0/LPD_AXI_NOC_0] [get_bd_intf_pins axi_noc_0/S04_AXI]
connect_bd_intf_net [get_bd_intf_pins CIPS_0/PMC_NOC_AXI_0] [get_bd_intf_pins axi_noc_0/S05_AXI]
connect_bd_net [get_bd_pins CIPS_0/fpd_cci_noc_axi0_clk] [get_bd_pins axi_noc_0/aclk0]
connect_bd_net [get_bd_pins CIPS_0/fpd_cci_noc_axi1_clk] [get_bd_pins axi_noc_0/aclk1]
connect_bd_net [get_bd_pins CIPS_0/fpd_cci_noc_axi2_clk] [get_bd_pins axi_noc_0/aclk2]
connect_bd_net [get_bd_pins CIPS_0/fpd_cci_noc_axi3_clk] [get_bd_pins axi_noc_0/aclk3]
connect_bd_net [get_bd_pins CIPS_0/lpd_axi_noc_clk] [get_bd_pins axi_noc_0/aclk4]
connect_bd_net [get_bd_pins CIPS_0/pmc_axi_noc_axi0_clk] [get_bd_pins axi_noc_0/aclk5]
connect_bd_net [get_bd_pins CIPS_0/pl0_ref_clk] [get_bd_pins CIPS_0/m_axi_fpd_aclk]
for {set i 6} {$i <= 8} {incr i} {
  connect_bd_net [get_bd_pins CIPS_0/pl0_ref_clk] [get_bd_pins axi_noc_0/aclk$i]
}
create_bd_port -dir O -type clk pl_clk0
create_bd_port -dir O -type rst pl_resetn0
connect_bd_net [get_bd_pins CIPS_0/pl0_ref_clk] [get_bd_ports pl_clk0]
connect_bd_net [get_bd_pins CIPS_0/pl0_resetn] [get_bd_ports pl_resetn0]
set_property -dict [list CONFIG.FREQ_HZ {333333008} CONFIG.ASSOCIATED_RESET {pl_resetn0}] [get_bd_ports pl_clk0]
create_bd_intf_port -mode Slave -vlnv xilinx.com:interface:aximm_rtl:1.0 S_AXI_WGT
create_bd_intf_port -mode Slave -vlnv xilinx.com:interface:aximm_rtl:1.0 S_AXI_FMAP_RD
create_bd_intf_port -mode Slave -vlnv xilinx.com:interface:aximm_rtl:1.0 S_AXI_FMAP_WR
create_bd_intf_port -mode Master -vlnv xilinx.com:interface:aximm_rtl:1.0 M_AXI_CTRL
foreach p {S_AXI_WGT S_AXI_FMAP_RD S_AXI_FMAP_WR} {
  set_property -dict [list CONFIG.PROTOCOL {AXI4} CONFIG.ADDR_WIDTH {49} CONFIG.DATA_WIDTH {128} CONFIG.FREQ_HZ {333333008} CONFIG.ID_WIDTH {16} CONFIG.HAS_BURST {1} CONFIG.HAS_LOCK {1} CONFIG.HAS_PROT {1} CONFIG.HAS_CACHE {1} CONFIG.HAS_QOS {1} CONFIG.HAS_REGION {1} CONFIG.HAS_WSTRB {1} CONFIG.HAS_BRESP {1} CONFIG.HAS_RRESP {1}] [get_bd_intf_ports $p]
}
set_property -dict [list CONFIG.PROTOCOL {AXI4} CONFIG.ADDR_WIDTH {40} CONFIG.DATA_WIDTH {128} CONFIG.FREQ_HZ {333333008} CONFIG.ID_WIDTH {16} CONFIG.HAS_BURST {1} CONFIG.HAS_LOCK {1} CONFIG.HAS_PROT {1} CONFIG.HAS_CACHE {1} CONFIG.HAS_QOS {1} CONFIG.HAS_WSTRB {1} CONFIG.HAS_BRESP {1} CONFIG.HAS_RRESP {1}] [get_bd_intf_ports M_AXI_CTRL]
connect_bd_intf_net [get_bd_intf_ports S_AXI_WGT] [get_bd_intf_pins axi_noc_0/S06_AXI]
connect_bd_intf_net [get_bd_intf_ports S_AXI_FMAP_RD] [get_bd_intf_pins axi_noc_0/S07_AXI]
connect_bd_intf_net [get_bd_intf_ports S_AXI_FMAP_WR] [get_bd_intf_pins axi_noc_0/S08_AXI]
connect_bd_intf_net [get_bd_intf_pins CIPS_0/M_AXI_FPD] [get_bd_intf_ports M_AXI_CTRL]
set_property CONFIG.ASSOCIATED_BUSIF {S_AXI_WGT:S_AXI_FMAP_RD:S_AXI_FMAP_WR:M_AXI_CTRL} [get_bd_ports pl_clk0]
assign_bd_address
validate_bd_design
puts "Validated"
exit
