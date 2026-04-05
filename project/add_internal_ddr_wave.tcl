set top_path "/tb_vck190_yolov5/dut/vck190_yolov5_top_i"
set ddr_bd_path "${top_path}/u_noc_ddr_bd/vck190_noc_ddr_bd_i/axi_noc_0/inst/MC0_ddrc/inst"
set ddr_phy_path "${ddr_bd_path}/noc_ddr4_phy/inst"
set ddr_rsp_path "${ddr_phy_path}/channel\[0\]/u_ddr_responder"
set ddr_model_path "${ddr_rsp_path}/inst"

if {[llength [get_objects ${ddr_phy_path}/bm_ddr4_act_n\[0\]]] == 0} {
    error "DDR PHY internal signals not found. Launch tb_vck190_yolov5 simulation first."
}

if {[llength [current_wave_config]] == 0} {
    create_wave_config
}

set grp_phy [add_wave_group "DDR PHY Internal"]
add_wave -into $grp_phy ${ddr_phy_path}/bm_ddr4_act_n\[0\]
add_wave -into $grp_phy ${ddr_phy_path}/bm_ddr4_reset_n\[0\]
add_wave -into $grp_phy ${ddr_phy_path}/bm_ddr4_ck_t\[0\]
add_wave -into $grp_phy ${ddr_phy_path}/bm_ddr4_ck_c\[0\]
add_wave -into $grp_phy ${ddr_phy_path}/bm_ddr4_cke\[0\]
add_wave -into $grp_phy ${ddr_phy_path}/bm_ddr4_cs_n\[0\]
add_wave -into $grp_phy ${ddr_phy_path}/bm_ddr4_odt\[0\]
add_wave -into $grp_phy ${ddr_phy_path}/bm_ddr4_bg\[0\]
add_wave -into $grp_phy ${ddr_phy_path}/bm_ddr4_ba\[0\]
add_wave -into $grp_phy ${ddr_phy_path}/bm_ddr4_adr\[0\]
add_wave -into $grp_phy ${ddr_phy_path}/bm_ddr4_dm_dbi_n\[0\]
add_wave -into $grp_phy ${ddr_phy_path}/bm_ddr4_dqs_t\[0\]
add_wave -into $grp_phy ${ddr_phy_path}/bm_ddr4_dqs_c\[0\]
add_wave -into $grp_phy ${ddr_phy_path}/bm_ddr4_dq\[0\]

set grp_rsp [add_wave_group "DDR Responder"]
add_wave -into $grp_rsp ${ddr_rsp_path}/ddr4_act_n
add_wave -into $grp_rsp ${ddr_rsp_path}/ddr4_reset_n
add_wave -into $grp_rsp ${ddr_rsp_path}/ddr4_ck_t
add_wave -into $grp_rsp ${ddr_rsp_path}/ddr4_ck_c
add_wave -into $grp_rsp ${ddr_rsp_path}/ddr4_cke
add_wave -into $grp_rsp ${ddr_rsp_path}/ddr4_cs_n
add_wave -into $grp_rsp ${ddr_rsp_path}/ddr4_odt
add_wave -into $grp_rsp ${ddr_rsp_path}/ddr4_bg
add_wave -into $grp_rsp ${ddr_rsp_path}/ddr4_ba
add_wave -into $grp_rsp ${ddr_rsp_path}/ddr4_adr
add_wave -into $grp_rsp ${ddr_rsp_path}/ddr4_dm_dbi_n
add_wave -into $grp_rsp ${ddr_rsp_path}/ddr4_dqs_t
add_wave -into $grp_rsp ${ddr_rsp_path}/ddr4_dqs_c
add_wave -into $grp_rsp ${ddr_rsp_path}/ddr4_dq

set grp_model [add_wave_group "DDR Model"]
add_wave -into $grp_model ${ddr_model_path}/*

set grp_axi [add_wave_group "AXI Traffic"]
add_wave -into $grp_axi ${top_path}/wgt_axi_arvalid
add_wave -into $grp_axi ${top_path}/wgt_axi_arready
add_wave -into $grp_axi ${top_path}/wgt_axi_araddr
add_wave -into $grp_axi ${top_path}/fmap_rd_axi_arvalid
add_wave -into $grp_axi ${top_path}/fmap_rd_axi_arready
add_wave -into $grp_axi ${top_path}/fmap_rd_axi_araddr
add_wave -into $grp_axi ${top_path}/fmap_wr_axi_awvalid
add_wave -into $grp_axi ${top_path}/fmap_wr_axi_awready
add_wave -into $grp_axi ${top_path}/fmap_wr_axi_awaddr
add_wave -into $grp_axi ${top_path}/fmap_wr_axi_wvalid
add_wave -into $grp_axi ${top_path}/fmap_wr_axi_wready
add_wave -into $grp_axi ${top_path}/fmap_wr_axi_bvalid
add_wave -into $grp_axi ${top_path}/fmap_wr_axi_bready

set_property needs_save false [current_wave_config]
