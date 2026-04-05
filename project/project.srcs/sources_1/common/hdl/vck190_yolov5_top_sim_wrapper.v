//Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
//--------------------------------------------------------------------------------
//Design : vck190_yolov5_top_sim_wrapper
//Purpose: Everest Simulation Wrapper netlist
//--------------------------------------------------------------------------------
`timescale 1 ps / 1 ps

module vck190_yolov5_top_sim_wrapper
   (ddr4_dimm1_act_n,
    ddr4_dimm1_adr,
    ddr4_dimm1_ba,
    ddr4_dimm1_bg,
    ddr4_dimm1_ck_c,
    ddr4_dimm1_ck_t,
    ddr4_dimm1_cke,
    ddr4_dimm1_cs_n,
    ddr4_dimm1_dm_n,
    ddr4_dimm1_dq,
    ddr4_dimm1_dqs_c,
    ddr4_dimm1_dqs_t,
    ddr4_dimm1_odt,
    ddr4_dimm1_reset_n,
    done,
    pl_clk0,
    pl_resetn0,
    start);
  output ddr4_dimm1_act_n;
  output [16:0]ddr4_dimm1_adr;
  output [1:0]ddr4_dimm1_ba;
  output [1:0]ddr4_dimm1_bg;
  output ddr4_dimm1_ck_c;
  output ddr4_dimm1_ck_t;
  output ddr4_dimm1_cke;
  output ddr4_dimm1_cs_n;
  inout [7:0]ddr4_dimm1_dm_n;
  inout [63:0]ddr4_dimm1_dq;
  inout [7:0]ddr4_dimm1_dqs_c;
  inout [7:0]ddr4_dimm1_dqs_t;
  output ddr4_dimm1_odt;
  output ddr4_dimm1_reset_n;
  output done;
  input pl_clk0;
  input pl_resetn0;
  input start;

  wire ddr4_dimm1_act_n_net;
  wire [16:0]ddr4_dimm1_adr_net;
  wire [1:0]ddr4_dimm1_ba_net;
  wire [1:0]ddr4_dimm1_bg_net;
  wire ddr4_dimm1_ck_c_net;
  wire ddr4_dimm1_ck_t_net;
  wire ddr4_dimm1_cke_net;
  wire ddr4_dimm1_cs_n_net;
  wire [7:0]ddr4_dimm1_dm_n_net;
  wire [63:0]ddr4_dimm1_dq_net;
  wire [7:0]ddr4_dimm1_dqs_c_net;
  wire [7:0]ddr4_dimm1_dqs_t_net;
  wire ddr4_dimm1_odt_net;
  wire ddr4_dimm1_reset_n_net;
  wire done_net;
  wire [0:0]nps_0_mnpp_n_credit_rdy_net;
  wire [7:0]nps_0_mnpp_n_credit_return_net;
  wire [181:0]nps_0_mnpp_n_flit_net;
  wire [7:0]nps_0_mnpp_n_valid_net;
  wire [0:0]nps_0_snpp_n_credit_rdy_net;
  wire [7:0]nps_0_snpp_n_credit_return_net;
  wire [181:0]nps_0_snpp_n_flit_net;
  wire [7:0]nps_0_snpp_n_valid_net;
  wire [0:0]nps_1_mnpp_s_credit_rdy_net;
  wire [7:0]nps_1_mnpp_s_credit_return_net;
  wire [181:0]nps_1_mnpp_s_flit_net;
  wire [7:0]nps_1_mnpp_s_valid_net;
  wire [0:0]nps_1_snpp_s_credit_rdy_net;
  wire [7:0]nps_1_snpp_s_credit_return_net;
  wire [181:0]nps_1_snpp_s_flit_net;
  wire [7:0]nps_1_snpp_s_valid_net;
  wire [0:0]nps_3_mnpp_s_credit_rdy_net;
  wire [7:0]nps_3_mnpp_s_credit_return_net;
  wire [181:0]nps_3_mnpp_s_flit_net;
  wire [7:0]nps_3_mnpp_s_valid_net;
  wire [0:0]nps_3_snpp_s_credit_rdy_net;
  wire [7:0]nps_3_snpp_s_credit_return_net;
  wire [181:0]nps_3_snpp_s_flit_net;
  wire [7:0]nps_3_snpp_s_valid_net;
  wire [0:0]nps_7_mnpp_s_credit_rdy_net;
  wire [7:0]nps_7_mnpp_s_credit_return_net;
  wire [181:0]nps_7_mnpp_s_flit_net;
  wire [7:0]nps_7_mnpp_s_valid_net;
  wire [0:0]nps_7_snpp_s_credit_rdy_net;
  wire [7:0]nps_7_snpp_s_credit_return_net;
  wire [181:0]nps_7_snpp_s_flit_net;
  wire [7:0]nps_7_snpp_s_valid_net;
  wire pl_clk0_net;
  wire pl_resetn0_net;
  wire start_net;

  assign ddr4_dimm1_act_n = ddr4_dimm1_act_n_net;
  assign ddr4_dimm1_adr[16:0] = ddr4_dimm1_adr_net;
  assign ddr4_dimm1_ba[1:0] = ddr4_dimm1_ba_net;
  assign ddr4_dimm1_bg[1:0] = ddr4_dimm1_bg_net;
  assign ddr4_dimm1_ck_c = ddr4_dimm1_ck_c_net;
  assign ddr4_dimm1_ck_t = ddr4_dimm1_ck_t_net;
  assign ddr4_dimm1_cke = ddr4_dimm1_cke_net;
  assign ddr4_dimm1_cs_n = ddr4_dimm1_cs_n_net;
  assign ddr4_dimm1_odt = ddr4_dimm1_odt_net;
  assign ddr4_dimm1_reset_n = ddr4_dimm1_reset_n_net;
  assign done = done_net;
  assign pl_clk0_net = pl_clk0;
  assign pl_resetn0_net = pl_resetn0;
  assign start_net = start;
  vck190_yolov5_top vck190_yolov5_top_i
       (.ddr4_dimm1_act_n(ddr4_dimm1_act_n_net),
        .ddr4_dimm1_adr(ddr4_dimm1_adr_net),
        .ddr4_dimm1_ba(ddr4_dimm1_ba_net),
        .ddr4_dimm1_bg(ddr4_dimm1_bg_net),
        .ddr4_dimm1_ck_c(ddr4_dimm1_ck_c_net),
        .ddr4_dimm1_ck_t(ddr4_dimm1_ck_t_net),
        .ddr4_dimm1_cke(ddr4_dimm1_cke_net),
        .ddr4_dimm1_cs_n(ddr4_dimm1_cs_n_net),
        .ddr4_dimm1_dm_n(ddr4_dimm1_dm_n[7:0]),
        .ddr4_dimm1_dq(ddr4_dimm1_dq[63:0]),
        .ddr4_dimm1_dqs_c(ddr4_dimm1_dqs_c[7:0]),
        .ddr4_dimm1_dqs_t(ddr4_dimm1_dqs_t[7:0]),
        .ddr4_dimm1_odt(ddr4_dimm1_odt_net),
        .ddr4_dimm1_reset_n(ddr4_dimm1_reset_n_net),
        .done(done_net),
        .pl_clk0(pl_clk0_net),
        .pl_resetn0(pl_resetn0_net),
        .start(start_net));
  xlnoc xlnoc_i
       (.nps_0_MNPP_N_credit_rdy(nps_0_mnpp_n_credit_rdy_net),
        .nps_0_MNPP_N_credit_return(nps_0_mnpp_n_credit_return_net),
        .nps_0_MNPP_N_flit(nps_0_mnpp_n_flit_net),
        .nps_0_MNPP_N_valid(nps_0_mnpp_n_valid_net),
        .nps_0_SNPP_N_credit_rdy(nps_0_snpp_n_credit_rdy_net),
        .nps_0_SNPP_N_credit_return(nps_0_snpp_n_credit_return_net),
        .nps_0_SNPP_N_flit(nps_0_snpp_n_flit_net),
        .nps_0_SNPP_N_valid(nps_0_snpp_n_valid_net),
        .nps_1_MNPP_S_credit_rdy(nps_1_mnpp_s_credit_rdy_net),
        .nps_1_MNPP_S_credit_return(nps_1_mnpp_s_credit_return_net),
        .nps_1_MNPP_S_flit(nps_1_mnpp_s_flit_net),
        .nps_1_MNPP_S_valid(nps_1_mnpp_s_valid_net),
        .nps_1_SNPP_S_credit_rdy(nps_1_snpp_s_credit_rdy_net),
        .nps_1_SNPP_S_credit_return(nps_1_snpp_s_credit_return_net),
        .nps_1_SNPP_S_flit(nps_1_snpp_s_flit_net),
        .nps_1_SNPP_S_valid(nps_1_snpp_s_valid_net),
        .nps_3_MNPP_S_credit_rdy(nps_3_mnpp_s_credit_rdy_net),
        .nps_3_MNPP_S_credit_return(nps_3_mnpp_s_credit_return_net),
        .nps_3_MNPP_S_flit(nps_3_mnpp_s_flit_net),
        .nps_3_MNPP_S_valid(nps_3_mnpp_s_valid_net),
        .nps_3_SNPP_S_credit_rdy(nps_3_snpp_s_credit_rdy_net),
        .nps_3_SNPP_S_credit_return(nps_3_snpp_s_credit_return_net),
        .nps_3_SNPP_S_flit(nps_3_snpp_s_flit_net),
        .nps_3_SNPP_S_valid(nps_3_snpp_s_valid_net),
        .nps_7_MNPP_S_credit_rdy(nps_7_mnpp_s_credit_rdy_net),
        .nps_7_MNPP_S_credit_return(nps_7_mnpp_s_credit_return_net),
        .nps_7_MNPP_S_flit(nps_7_mnpp_s_flit_net),
        .nps_7_MNPP_S_valid(nps_7_mnpp_s_valid_net),
        .nps_7_SNPP_S_credit_rdy(nps_7_snpp_s_credit_rdy_net),
        .nps_7_SNPP_S_credit_return(nps_7_snpp_s_credit_return_net),
        .nps_7_SNPP_S_flit(nps_7_snpp_s_flit_net),
        .nps_7_SNPP_S_valid(nps_7_snpp_s_valid_net));

assign vck190_yolov5_top_i.u_noc_ddr_bd.vck190_noc_ddr_bd_i.axi_noc_0.inst.mc0_ddrc_noc2dmc_credit_rdy_0 = nps_0_mnpp_n_credit_rdy_net;
assign nps_0_mnpp_n_credit_return_net = vck190_yolov5_top_i.u_noc_ddr_bd.vck190_noc_ddr_bd_i.axi_noc_0.inst.mc0_ddrc_dmc2noc_credit_rtn_0;
assign vck190_yolov5_top_i.u_noc_ddr_bd.vck190_noc_ddr_bd_i.axi_noc_0.inst.mc0_ddrc_noc2dmc_data_in_0 = nps_0_mnpp_n_flit_net;
assign vck190_yolov5_top_i.u_noc_ddr_bd.vck190_noc_ddr_bd_i.axi_noc_0.inst.mc0_ddrc_noc2dmc_valid_in_0 = nps_0_mnpp_n_valid_net;
assign nps_0_snpp_n_credit_rdy_net = vck190_yolov5_top_i.u_noc_ddr_bd.vck190_noc_ddr_bd_i.axi_noc_0.inst.mc0_ddrc_dmc2noc_credit_rdy_0;
assign vck190_yolov5_top_i.u_noc_ddr_bd.vck190_noc_ddr_bd_i.axi_noc_0.inst.mc0_ddrc_noc2dmc_credit_rtn_0 = nps_0_snpp_n_credit_return_net;
assign nps_0_snpp_n_flit_net = vck190_yolov5_top_i.u_noc_ddr_bd.vck190_noc_ddr_bd_i.axi_noc_0.inst.mc0_ddrc_dmc2noc_data_out_0;
assign nps_0_snpp_n_valid_net = vck190_yolov5_top_i.u_noc_ddr_bd.vck190_noc_ddr_bd_i.axi_noc_0.inst.mc0_ddrc_dmc2noc_valid_out_0;
assign vck190_yolov5_top_i.u_noc_ddr_bd.vck190_noc_ddr_bd_i.axi_noc_0.inst.s00_axi_nmu_if_noc_npp_in_noc_credit_rdy = nps_1_mnpp_s_credit_rdy_net;
assign nps_1_mnpp_s_credit_return_net = vck190_yolov5_top_i.u_noc_ddr_bd.vck190_noc_ddr_bd_i.axi_noc_0.inst.s00_axi_nmu_if_noc_npp_in_noc_credit_return;
assign vck190_yolov5_top_i.u_noc_ddr_bd.vck190_noc_ddr_bd_i.axi_noc_0.inst.s00_axi_nmu_if_noc_npp_in_noc_flit = nps_1_mnpp_s_flit_net;
assign vck190_yolov5_top_i.u_noc_ddr_bd.vck190_noc_ddr_bd_i.axi_noc_0.inst.s00_axi_nmu_if_noc_npp_in_noc_valid = nps_1_mnpp_s_valid_net;
assign nps_1_snpp_s_credit_rdy_net = vck190_yolov5_top_i.u_noc_ddr_bd.vck190_noc_ddr_bd_i.axi_noc_0.inst.s00_axi_nmu_if_noc_npp_out_noc_credit_rdy;
assign vck190_yolov5_top_i.u_noc_ddr_bd.vck190_noc_ddr_bd_i.axi_noc_0.inst.s00_axi_nmu_if_noc_npp_out_noc_credit_return = nps_1_snpp_s_credit_return_net;
assign nps_1_snpp_s_flit_net = vck190_yolov5_top_i.u_noc_ddr_bd.vck190_noc_ddr_bd_i.axi_noc_0.inst.s00_axi_nmu_if_noc_npp_out_noc_flit;
assign nps_1_snpp_s_valid_net = vck190_yolov5_top_i.u_noc_ddr_bd.vck190_noc_ddr_bd_i.axi_noc_0.inst.s00_axi_nmu_if_noc_npp_out_noc_valid;
assign vck190_yolov5_top_i.u_noc_ddr_bd.vck190_noc_ddr_bd_i.axi_noc_0.inst.s01_axi_nmu_if_noc_npp_in_noc_credit_rdy = nps_3_mnpp_s_credit_rdy_net;
assign nps_3_mnpp_s_credit_return_net = vck190_yolov5_top_i.u_noc_ddr_bd.vck190_noc_ddr_bd_i.axi_noc_0.inst.s01_axi_nmu_if_noc_npp_in_noc_credit_return;
assign vck190_yolov5_top_i.u_noc_ddr_bd.vck190_noc_ddr_bd_i.axi_noc_0.inst.s01_axi_nmu_if_noc_npp_in_noc_flit = nps_3_mnpp_s_flit_net;
assign vck190_yolov5_top_i.u_noc_ddr_bd.vck190_noc_ddr_bd_i.axi_noc_0.inst.s01_axi_nmu_if_noc_npp_in_noc_valid = nps_3_mnpp_s_valid_net;
assign nps_3_snpp_s_credit_rdy_net = vck190_yolov5_top_i.u_noc_ddr_bd.vck190_noc_ddr_bd_i.axi_noc_0.inst.s01_axi_nmu_if_noc_npp_out_noc_credit_rdy;
assign vck190_yolov5_top_i.u_noc_ddr_bd.vck190_noc_ddr_bd_i.axi_noc_0.inst.s01_axi_nmu_if_noc_npp_out_noc_credit_return = nps_3_snpp_s_credit_return_net;
assign nps_3_snpp_s_flit_net = vck190_yolov5_top_i.u_noc_ddr_bd.vck190_noc_ddr_bd_i.axi_noc_0.inst.s01_axi_nmu_if_noc_npp_out_noc_flit;
assign nps_3_snpp_s_valid_net = vck190_yolov5_top_i.u_noc_ddr_bd.vck190_noc_ddr_bd_i.axi_noc_0.inst.s01_axi_nmu_if_noc_npp_out_noc_valid;
assign vck190_yolov5_top_i.u_noc_ddr_bd.vck190_noc_ddr_bd_i.axi_noc_0.inst.s02_axi_nmu_if_noc_npp_in_noc_credit_rdy = nps_7_mnpp_s_credit_rdy_net;
assign nps_7_mnpp_s_credit_return_net = vck190_yolov5_top_i.u_noc_ddr_bd.vck190_noc_ddr_bd_i.axi_noc_0.inst.s02_axi_nmu_if_noc_npp_in_noc_credit_return;
assign vck190_yolov5_top_i.u_noc_ddr_bd.vck190_noc_ddr_bd_i.axi_noc_0.inst.s02_axi_nmu_if_noc_npp_in_noc_flit = nps_7_mnpp_s_flit_net;
assign vck190_yolov5_top_i.u_noc_ddr_bd.vck190_noc_ddr_bd_i.axi_noc_0.inst.s02_axi_nmu_if_noc_npp_in_noc_valid = nps_7_mnpp_s_valid_net;
assign nps_7_snpp_s_credit_rdy_net = vck190_yolov5_top_i.u_noc_ddr_bd.vck190_noc_ddr_bd_i.axi_noc_0.inst.s02_axi_nmu_if_noc_npp_out_noc_credit_rdy;
assign vck190_yolov5_top_i.u_noc_ddr_bd.vck190_noc_ddr_bd_i.axi_noc_0.inst.s02_axi_nmu_if_noc_npp_out_noc_credit_return = nps_7_snpp_s_credit_return_net;
assign nps_7_snpp_s_flit_net = vck190_yolov5_top_i.u_noc_ddr_bd.vck190_noc_ddr_bd_i.axi_noc_0.inst.s02_axi_nmu_if_noc_npp_out_noc_flit;
assign nps_7_snpp_s_valid_net = vck190_yolov5_top_i.u_noc_ddr_bd.vck190_noc_ddr_bd_i.axi_noc_0.inst.s02_axi_nmu_if_noc_npp_out_noc_valid;

endmodule