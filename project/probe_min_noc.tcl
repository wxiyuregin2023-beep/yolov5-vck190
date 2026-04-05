create_project -in_memory -part xcvc1902-vsva2197-2MP-e-S
set_property board_part xilinx.com:vck190:part0:3.1 [current_project]
create_bd_design probe_min_noc
create_bd_cell -type ip -vlnv xilinx.com:ip:axi_noc:1.0 axi_noc_0
set_property -dict [list \
  CONFIG.NUM_SI {3} \
  CONFIG.NUM_MI {0} \
  CONFIG.NUM_CLKS {1} \
  CONFIG.CONTROLLERTYPE {DDR4_SDRAM} \
  CONFIG.NUM_MC {1} \
  CONFIG.NUM_MCP {1} \
  CONFIG.MC_BOARD_INTRF_EN {true} \
  CONFIG.MC0_CONFIG_NUM {config17} \
  CONFIG.CH0_DDR4_0_BOARD_INTERFACE {ddr4_dimm1} \
  CONFIG.sys_clk0_BOARD_INTERFACE {ddr4_dimm1_sma_clk} \
  CONFIG.MC_INPUT_FREQUENCY0 {200.000} \
  CONFIG.MC_INPUTCLK0_PERIOD {5000} \
  CONFIG.MC_MEMORY_DEVICETYPE {UDIMMs} \
  CONFIG.MC_MEMORY_SPEEDGRADE {DDR4-3200AA(22-22-22)} \
] [get_bd_cells axi_noc_0]
puts "INTF_PINS=[lsort [get_bd_intf_pins -of_objects [get_bd_cells axi_noc_0]]]"
puts "PINS=[lsort [get_bd_pins -of_objects [get_bd_cells axi_noc_0]]]"
exit
