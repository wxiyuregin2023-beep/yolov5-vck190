if {$argc >= 1} {
    set project_path [string map {\\ /} [lindex $argv 0]]
} else {
    set project_path "project.xpr"
}

if {![file exists $project_path]} {
    if {[file exists "project.xpr"]} {
        puts "Falling back to relative project path: project.xpr"
        set project_path "project.xpr"
    }
}

set design_name "vck190_noc_ddr_bd"
set pl_clk_freq_hz 200000000
set pl_axi_data_width 512
set pl_axi_addr_width 64
set pl_axi_id_width 16

proc require_object {obj msg} {
    if {$obj eq ""} {
        error $msg
    }
    return $obj
}

proc configure_axi_slave_port {port_name addr_width data_width id_width freq_hz} {
    set_property -dict [list \
        CONFIG.PROTOCOL {AXI4} \
        CONFIG.ADDR_WIDTH $addr_width \
        CONFIG.DATA_WIDTH $data_width \
        CONFIG.FREQ_HZ $freq_hz \
        CONFIG.ID_WIDTH $id_width \
        CONFIG.HAS_BURST {1} \
        CONFIG.HAS_LOCK {1} \
        CONFIG.HAS_PROT {1} \
        CONFIG.HAS_CACHE {1} \
        CONFIG.HAS_QOS {1} \
        CONFIG.HAS_REGION {1} \
        CONFIG.HAS_WSTRB {1} \
        CONFIG.HAS_BRESP {1} \
        CONFIG.HAS_RRESP {1} \
    ] [get_bd_intf_ports $port_name]
}

proc create_vck190_bd {design_name pl_clk_freq_hz pl_axi_data_width pl_axi_addr_width pl_axi_id_width} {
    create_bd_design $design_name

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

    create_bd_port -dir I -type clk -freq_hz $pl_clk_freq_hz pl_clk0
    create_bd_port -dir I -type rst pl_resetn0
    set_property -dict [list \
        CONFIG.FREQ_HZ $pl_clk_freq_hz \
        CONFIG.ASSOCIATED_RESET {pl_resetn0} \
    ] [get_bd_ports pl_clk0]
    set_property -dict [list CONFIG.POLARITY {ACTIVE_LOW}] [get_bd_ports pl_resetn0]

    connect_bd_net [get_bd_ports pl_clk0] [get_bd_pins axi_noc_0/aclk0]
    set_property CONFIG.ASSOCIATED_BUSIF {S00_AXI:S01_AXI:S02_AXI} [get_bd_pins axi_noc_0/aclk0]

    apply_bd_automation -rule xilinx.com:bd_rule:board -config {
        Board_Interface {ddr4_dimm1 ( DDR4 DIMM1 )}
        Manual_Source {Auto}
    } [get_bd_intf_pins axi_noc_0/CH0_DDR4_0]

    apply_bd_automation -rule xilinx.com:bd_rule:board -config {
        Board_Interface {ddr4_dimm1_sma_clk ( DDR4 DIMM1 SMA Clock )}
        Manual_Source {Auto}
    } [get_bd_intf_pins axi_noc_0/sys_clk0]

    if {[llength [get_bd_intf_ports -quiet ddr4_dimm1_sma_clk]] != 0} {
        set_property CONFIG.FREQ_HZ $pl_clk_freq_hz [get_bd_intf_ports ddr4_dimm1_sma_clk]
    }

    foreach p {S00_AXI S01_AXI S02_AXI} {
        set_property CONFIG.CONNECTIONS [dict create MC_0 {
            read_bw {128}
            write_bw {128}
            read_avg_burst {16}
            write_avg_burst {16}
        }] [get_bd_intf_pins axi_noc_0/$p]
    }

    create_bd_intf_port -mode Slave -vlnv xilinx.com:interface:aximm_rtl:1.0 S_AXI_WGT
    create_bd_intf_port -mode Slave -vlnv xilinx.com:interface:aximm_rtl:1.0 S_AXI_FMAP_RD
    create_bd_intf_port -mode Slave -vlnv xilinx.com:interface:aximm_rtl:1.0 S_AXI_FMAP_WR

    foreach p {S_AXI_WGT S_AXI_FMAP_RD S_AXI_FMAP_WR} {
        configure_axi_slave_port $p $pl_axi_addr_width $pl_axi_data_width $pl_axi_id_width $pl_clk_freq_hz
    }

    connect_bd_intf_net [get_bd_intf_ports S_AXI_WGT]     [get_bd_intf_pins axi_noc_0/S00_AXI]
    connect_bd_intf_net [get_bd_intf_ports S_AXI_FMAP_RD] [get_bd_intf_pins axi_noc_0/S01_AXI]
    connect_bd_intf_net [get_bd_intf_ports S_AXI_FMAP_WR] [get_bd_intf_pins axi_noc_0/S02_AXI]

    set_property CONFIG.ASSOCIATED_BUSIF {S_AXI_WGT:S_AXI_FMAP_RD:S_AXI_FMAP_WR} [get_bd_ports pl_clk0]

    validate_bd_design
    save_bd_design
}

puts "Opening project: $project_path"
open_project $project_path
set_property target_language Verilog [current_project]

set existing_bd [get_files -quiet */${design_name}.bd]
if {[llength $existing_bd] != 0} {
    foreach bd_file $existing_bd {
        puts "Removing existing block design from project: $bd_file"
        remove_files $bd_file
    }
}

puts "Creating block design: $design_name"
create_vck190_bd $design_name $pl_clk_freq_hz $pl_axi_data_width $pl_axi_addr_width $pl_axi_id_width

set bd_file [require_object [lindex [get_files -quiet */${design_name}.bd] 0] "Unable to locate generated BD file."]
generate_target all $bd_file
set wrapper_file [make_wrapper -files [list $bd_file] -top]

if {[llength [get_files -quiet $wrapper_file]] == 0} {
    add_files -norecurse $wrapper_file
}

update_compile_order -fileset sources_1
close_project

puts "BD generation completed: $design_name"
