create_project -in_memory -part xcvc1902-vsva2197-2MP-e-S
set_property board_part xilinx.com:vck190:part0:3.1 [current_project]
create_bd_design probe_bd5
create_bd_cell -type ip -vlnv xilinx.com:ip:versal_cips:* CIPS_0
apply_bd_automation -rule xilinx.com:bd_rule:cips -config { board_preset {Yes} boot_config {JTAG} configure_noc {Add new AXI NoC} debug_config {Custom} design_flow {Full System} mc_type {DDR4} num_mc {1} pl_clocks {1} pl_resets {1}} [get_bd_cells CIPS_0]
foreach p {S00_AXI S01_AXI S02_AXI S03_AXI S04_AXI S05_AXI} {
  puts "$p.CONNECTIONS=[get_property CONFIG.CONNECTIONS [get_bd_intf_pins axi_noc_0/$p]]"
  puts "$p.CATEGORY=[get_property CONFIG.CATEGORY [get_bd_intf_pins axi_noc_0/$p]]"
}
exit
