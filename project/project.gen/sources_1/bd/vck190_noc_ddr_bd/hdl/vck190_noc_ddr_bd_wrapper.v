//Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
//--------------------------------------------------------------------------------
//Tool Version: Vivado v.2022.2 (win64) Build 3671981 Fri Oct 14 05:00:03 MDT 2022
//Date        : Thu Mar 26 14:42:35 2026
//Host        : DESKTOP-ISTDRED running 64-bit major release  (build 9200)
//Command     : generate_target vck190_noc_ddr_bd_wrapper.bd
//Design      : vck190_noc_ddr_bd_wrapper
//Purpose     : IP block netlist
//--------------------------------------------------------------------------------
`timescale 1 ps / 1 ps

module vck190_noc_ddr_bd_wrapper
   (S_AXI_FMAP_RD_araddr,
    S_AXI_FMAP_RD_arburst,
    S_AXI_FMAP_RD_arcache,
    S_AXI_FMAP_RD_arid,
    S_AXI_FMAP_RD_arlen,
    S_AXI_FMAP_RD_arlock,
    S_AXI_FMAP_RD_arprot,
    S_AXI_FMAP_RD_arqos,
    S_AXI_FMAP_RD_arready,
    S_AXI_FMAP_RD_arregion,
    S_AXI_FMAP_RD_arsize,
    S_AXI_FMAP_RD_arvalid,
    S_AXI_FMAP_RD_awaddr,
    S_AXI_FMAP_RD_awburst,
    S_AXI_FMAP_RD_awcache,
    S_AXI_FMAP_RD_awid,
    S_AXI_FMAP_RD_awlen,
    S_AXI_FMAP_RD_awlock,
    S_AXI_FMAP_RD_awprot,
    S_AXI_FMAP_RD_awqos,
    S_AXI_FMAP_RD_awready,
    S_AXI_FMAP_RD_awregion,
    S_AXI_FMAP_RD_awsize,
    S_AXI_FMAP_RD_awvalid,
    S_AXI_FMAP_RD_bid,
    S_AXI_FMAP_RD_bready,
    S_AXI_FMAP_RD_bresp,
    S_AXI_FMAP_RD_bvalid,
    S_AXI_FMAP_RD_rdata,
    S_AXI_FMAP_RD_rid,
    S_AXI_FMAP_RD_rlast,
    S_AXI_FMAP_RD_rready,
    S_AXI_FMAP_RD_rresp,
    S_AXI_FMAP_RD_rvalid,
    S_AXI_FMAP_RD_wdata,
    S_AXI_FMAP_RD_wlast,
    S_AXI_FMAP_RD_wready,
    S_AXI_FMAP_RD_wstrb,
    S_AXI_FMAP_RD_wvalid,
    S_AXI_FMAP_WR_araddr,
    S_AXI_FMAP_WR_arburst,
    S_AXI_FMAP_WR_arcache,
    S_AXI_FMAP_WR_arid,
    S_AXI_FMAP_WR_arlen,
    S_AXI_FMAP_WR_arlock,
    S_AXI_FMAP_WR_arprot,
    S_AXI_FMAP_WR_arqos,
    S_AXI_FMAP_WR_arready,
    S_AXI_FMAP_WR_arregion,
    S_AXI_FMAP_WR_arsize,
    S_AXI_FMAP_WR_arvalid,
    S_AXI_FMAP_WR_awaddr,
    S_AXI_FMAP_WR_awburst,
    S_AXI_FMAP_WR_awcache,
    S_AXI_FMAP_WR_awid,
    S_AXI_FMAP_WR_awlen,
    S_AXI_FMAP_WR_awlock,
    S_AXI_FMAP_WR_awprot,
    S_AXI_FMAP_WR_awqos,
    S_AXI_FMAP_WR_awready,
    S_AXI_FMAP_WR_awregion,
    S_AXI_FMAP_WR_awsize,
    S_AXI_FMAP_WR_awvalid,
    S_AXI_FMAP_WR_bid,
    S_AXI_FMAP_WR_bready,
    S_AXI_FMAP_WR_bresp,
    S_AXI_FMAP_WR_bvalid,
    S_AXI_FMAP_WR_rdata,
    S_AXI_FMAP_WR_rid,
    S_AXI_FMAP_WR_rlast,
    S_AXI_FMAP_WR_rready,
    S_AXI_FMAP_WR_rresp,
    S_AXI_FMAP_WR_rvalid,
    S_AXI_FMAP_WR_wdata,
    S_AXI_FMAP_WR_wlast,
    S_AXI_FMAP_WR_wready,
    S_AXI_FMAP_WR_wstrb,
    S_AXI_FMAP_WR_wvalid,
    S_AXI_WGT_araddr,
    S_AXI_WGT_arburst,
    S_AXI_WGT_arcache,
    S_AXI_WGT_arid,
    S_AXI_WGT_arlen,
    S_AXI_WGT_arlock,
    S_AXI_WGT_arprot,
    S_AXI_WGT_arqos,
    S_AXI_WGT_arready,
    S_AXI_WGT_arregion,
    S_AXI_WGT_arsize,
    S_AXI_WGT_arvalid,
    S_AXI_WGT_awaddr,
    S_AXI_WGT_awburst,
    S_AXI_WGT_awcache,
    S_AXI_WGT_awid,
    S_AXI_WGT_awlen,
    S_AXI_WGT_awlock,
    S_AXI_WGT_awprot,
    S_AXI_WGT_awqos,
    S_AXI_WGT_awready,
    S_AXI_WGT_awregion,
    S_AXI_WGT_awsize,
    S_AXI_WGT_awvalid,
    S_AXI_WGT_bid,
    S_AXI_WGT_bready,
    S_AXI_WGT_bresp,
    S_AXI_WGT_bvalid,
    S_AXI_WGT_rdata,
    S_AXI_WGT_rid,
    S_AXI_WGT_rlast,
    S_AXI_WGT_rready,
    S_AXI_WGT_rresp,
    S_AXI_WGT_rvalid,
    S_AXI_WGT_wdata,
    S_AXI_WGT_wlast,
    S_AXI_WGT_wready,
    S_AXI_WGT_wstrb,
    S_AXI_WGT_wvalid,
    ddr4_dimm1_act_n,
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
    pl_clk0);
  input [63:0]S_AXI_FMAP_RD_araddr;
  input [1:0]S_AXI_FMAP_RD_arburst;
  input [3:0]S_AXI_FMAP_RD_arcache;
  input [15:0]S_AXI_FMAP_RD_arid;
  input [7:0]S_AXI_FMAP_RD_arlen;
  input [0:0]S_AXI_FMAP_RD_arlock;
  input [2:0]S_AXI_FMAP_RD_arprot;
  input [3:0]S_AXI_FMAP_RD_arqos;
  output [0:0]S_AXI_FMAP_RD_arready;
  input [3:0]S_AXI_FMAP_RD_arregion;
  input [2:0]S_AXI_FMAP_RD_arsize;
  input [0:0]S_AXI_FMAP_RD_arvalid;
  input [63:0]S_AXI_FMAP_RD_awaddr;
  input [1:0]S_AXI_FMAP_RD_awburst;
  input [3:0]S_AXI_FMAP_RD_awcache;
  input [15:0]S_AXI_FMAP_RD_awid;
  input [7:0]S_AXI_FMAP_RD_awlen;
  input [0:0]S_AXI_FMAP_RD_awlock;
  input [2:0]S_AXI_FMAP_RD_awprot;
  input [3:0]S_AXI_FMAP_RD_awqos;
  output [0:0]S_AXI_FMAP_RD_awready;
  input [3:0]S_AXI_FMAP_RD_awregion;
  input [2:0]S_AXI_FMAP_RD_awsize;
  input [0:0]S_AXI_FMAP_RD_awvalid;
  output [15:0]S_AXI_FMAP_RD_bid;
  input [0:0]S_AXI_FMAP_RD_bready;
  output [1:0]S_AXI_FMAP_RD_bresp;
  output [0:0]S_AXI_FMAP_RD_bvalid;
  output [511:0]S_AXI_FMAP_RD_rdata;
  output [15:0]S_AXI_FMAP_RD_rid;
  output [0:0]S_AXI_FMAP_RD_rlast;
  input [0:0]S_AXI_FMAP_RD_rready;
  output [1:0]S_AXI_FMAP_RD_rresp;
  output [0:0]S_AXI_FMAP_RD_rvalid;
  input [511:0]S_AXI_FMAP_RD_wdata;
  input [0:0]S_AXI_FMAP_RD_wlast;
  output [0:0]S_AXI_FMAP_RD_wready;
  input [63:0]S_AXI_FMAP_RD_wstrb;
  input [0:0]S_AXI_FMAP_RD_wvalid;
  input [63:0]S_AXI_FMAP_WR_araddr;
  input [1:0]S_AXI_FMAP_WR_arburst;
  input [3:0]S_AXI_FMAP_WR_arcache;
  input [15:0]S_AXI_FMAP_WR_arid;
  input [7:0]S_AXI_FMAP_WR_arlen;
  input [0:0]S_AXI_FMAP_WR_arlock;
  input [2:0]S_AXI_FMAP_WR_arprot;
  input [3:0]S_AXI_FMAP_WR_arqos;
  output [0:0]S_AXI_FMAP_WR_arready;
  input [3:0]S_AXI_FMAP_WR_arregion;
  input [2:0]S_AXI_FMAP_WR_arsize;
  input [0:0]S_AXI_FMAP_WR_arvalid;
  input [63:0]S_AXI_FMAP_WR_awaddr;
  input [1:0]S_AXI_FMAP_WR_awburst;
  input [3:0]S_AXI_FMAP_WR_awcache;
  input [15:0]S_AXI_FMAP_WR_awid;
  input [7:0]S_AXI_FMAP_WR_awlen;
  input [0:0]S_AXI_FMAP_WR_awlock;
  input [2:0]S_AXI_FMAP_WR_awprot;
  input [3:0]S_AXI_FMAP_WR_awqos;
  output [0:0]S_AXI_FMAP_WR_awready;
  input [3:0]S_AXI_FMAP_WR_awregion;
  input [2:0]S_AXI_FMAP_WR_awsize;
  input [0:0]S_AXI_FMAP_WR_awvalid;
  output [15:0]S_AXI_FMAP_WR_bid;
  input [0:0]S_AXI_FMAP_WR_bready;
  output [1:0]S_AXI_FMAP_WR_bresp;
  output [0:0]S_AXI_FMAP_WR_bvalid;
  output [511:0]S_AXI_FMAP_WR_rdata;
  output [15:0]S_AXI_FMAP_WR_rid;
  output [0:0]S_AXI_FMAP_WR_rlast;
  input [0:0]S_AXI_FMAP_WR_rready;
  output [1:0]S_AXI_FMAP_WR_rresp;
  output [0:0]S_AXI_FMAP_WR_rvalid;
  input [511:0]S_AXI_FMAP_WR_wdata;
  input [0:0]S_AXI_FMAP_WR_wlast;
  output [0:0]S_AXI_FMAP_WR_wready;
  input [63:0]S_AXI_FMAP_WR_wstrb;
  input [0:0]S_AXI_FMAP_WR_wvalid;
  input [63:0]S_AXI_WGT_araddr;
  input [1:0]S_AXI_WGT_arburst;
  input [3:0]S_AXI_WGT_arcache;
  input [15:0]S_AXI_WGT_arid;
  input [7:0]S_AXI_WGT_arlen;
  input [0:0]S_AXI_WGT_arlock;
  input [2:0]S_AXI_WGT_arprot;
  input [3:0]S_AXI_WGT_arqos;
  output [0:0]S_AXI_WGT_arready;
  input [3:0]S_AXI_WGT_arregion;
  input [2:0]S_AXI_WGT_arsize;
  input [0:0]S_AXI_WGT_arvalid;
  input [63:0]S_AXI_WGT_awaddr;
  input [1:0]S_AXI_WGT_awburst;
  input [3:0]S_AXI_WGT_awcache;
  input [15:0]S_AXI_WGT_awid;
  input [7:0]S_AXI_WGT_awlen;
  input [0:0]S_AXI_WGT_awlock;
  input [2:0]S_AXI_WGT_awprot;
  input [3:0]S_AXI_WGT_awqos;
  output [0:0]S_AXI_WGT_awready;
  input [3:0]S_AXI_WGT_awregion;
  input [2:0]S_AXI_WGT_awsize;
  input [0:0]S_AXI_WGT_awvalid;
  output [15:0]S_AXI_WGT_bid;
  input [0:0]S_AXI_WGT_bready;
  output [1:0]S_AXI_WGT_bresp;
  output [0:0]S_AXI_WGT_bvalid;
  output [511:0]S_AXI_WGT_rdata;
  output [15:0]S_AXI_WGT_rid;
  output [0:0]S_AXI_WGT_rlast;
  input [0:0]S_AXI_WGT_rready;
  output [1:0]S_AXI_WGT_rresp;
  output [0:0]S_AXI_WGT_rvalid;
  input [511:0]S_AXI_WGT_wdata;
  input [0:0]S_AXI_WGT_wlast;
  output [0:0]S_AXI_WGT_wready;
  input [63:0]S_AXI_WGT_wstrb;
  input [0:0]S_AXI_WGT_wvalid;
  output [0:0]ddr4_dimm1_act_n;
  output [16:0]ddr4_dimm1_adr;
  output [1:0]ddr4_dimm1_ba;
  output [1:0]ddr4_dimm1_bg;
  output [0:0]ddr4_dimm1_ck_c;
  output [0:0]ddr4_dimm1_ck_t;
  output [0:0]ddr4_dimm1_cke;
  output [0:0]ddr4_dimm1_cs_n;
  inout [7:0]ddr4_dimm1_dm_n;
  inout [63:0]ddr4_dimm1_dq;
  inout [7:0]ddr4_dimm1_dqs_c;
  inout [7:0]ddr4_dimm1_dqs_t;
  output [0:0]ddr4_dimm1_odt;
  output [0:0]ddr4_dimm1_reset_n;
  input pl_clk0;

  wire [63:0]S_AXI_FMAP_RD_araddr;
  wire [1:0]S_AXI_FMAP_RD_arburst;
  wire [3:0]S_AXI_FMAP_RD_arcache;
  wire [15:0]S_AXI_FMAP_RD_arid;
  wire [7:0]S_AXI_FMAP_RD_arlen;
  wire [0:0]S_AXI_FMAP_RD_arlock;
  wire [2:0]S_AXI_FMAP_RD_arprot;
  wire [3:0]S_AXI_FMAP_RD_arqos;
  wire [0:0]S_AXI_FMAP_RD_arready;
  wire [3:0]S_AXI_FMAP_RD_arregion;
  wire [2:0]S_AXI_FMAP_RD_arsize;
  wire [0:0]S_AXI_FMAP_RD_arvalid;
  wire [63:0]S_AXI_FMAP_RD_awaddr;
  wire [1:0]S_AXI_FMAP_RD_awburst;
  wire [3:0]S_AXI_FMAP_RD_awcache;
  wire [15:0]S_AXI_FMAP_RD_awid;
  wire [7:0]S_AXI_FMAP_RD_awlen;
  wire [0:0]S_AXI_FMAP_RD_awlock;
  wire [2:0]S_AXI_FMAP_RD_awprot;
  wire [3:0]S_AXI_FMAP_RD_awqos;
  wire [0:0]S_AXI_FMAP_RD_awready;
  wire [3:0]S_AXI_FMAP_RD_awregion;
  wire [2:0]S_AXI_FMAP_RD_awsize;
  wire [0:0]S_AXI_FMAP_RD_awvalid;
  wire [15:0]S_AXI_FMAP_RD_bid;
  wire [0:0]S_AXI_FMAP_RD_bready;
  wire [1:0]S_AXI_FMAP_RD_bresp;
  wire [0:0]S_AXI_FMAP_RD_bvalid;
  wire [511:0]S_AXI_FMAP_RD_rdata;
  wire [15:0]S_AXI_FMAP_RD_rid;
  wire [0:0]S_AXI_FMAP_RD_rlast;
  wire [0:0]S_AXI_FMAP_RD_rready;
  wire [1:0]S_AXI_FMAP_RD_rresp;
  wire [0:0]S_AXI_FMAP_RD_rvalid;
  wire [511:0]S_AXI_FMAP_RD_wdata;
  wire [0:0]S_AXI_FMAP_RD_wlast;
  wire [0:0]S_AXI_FMAP_RD_wready;
  wire [63:0]S_AXI_FMAP_RD_wstrb;
  wire [0:0]S_AXI_FMAP_RD_wvalid;
  wire [63:0]S_AXI_FMAP_WR_araddr;
  wire [1:0]S_AXI_FMAP_WR_arburst;
  wire [3:0]S_AXI_FMAP_WR_arcache;
  wire [15:0]S_AXI_FMAP_WR_arid;
  wire [7:0]S_AXI_FMAP_WR_arlen;
  wire [0:0]S_AXI_FMAP_WR_arlock;
  wire [2:0]S_AXI_FMAP_WR_arprot;
  wire [3:0]S_AXI_FMAP_WR_arqos;
  wire [0:0]S_AXI_FMAP_WR_arready;
  wire [3:0]S_AXI_FMAP_WR_arregion;
  wire [2:0]S_AXI_FMAP_WR_arsize;
  wire [0:0]S_AXI_FMAP_WR_arvalid;
  wire [63:0]S_AXI_FMAP_WR_awaddr;
  wire [1:0]S_AXI_FMAP_WR_awburst;
  wire [3:0]S_AXI_FMAP_WR_awcache;
  wire [15:0]S_AXI_FMAP_WR_awid;
  wire [7:0]S_AXI_FMAP_WR_awlen;
  wire [0:0]S_AXI_FMAP_WR_awlock;
  wire [2:0]S_AXI_FMAP_WR_awprot;
  wire [3:0]S_AXI_FMAP_WR_awqos;
  wire [0:0]S_AXI_FMAP_WR_awready;
  wire [3:0]S_AXI_FMAP_WR_awregion;
  wire [2:0]S_AXI_FMAP_WR_awsize;
  wire [0:0]S_AXI_FMAP_WR_awvalid;
  wire [15:0]S_AXI_FMAP_WR_bid;
  wire [0:0]S_AXI_FMAP_WR_bready;
  wire [1:0]S_AXI_FMAP_WR_bresp;
  wire [0:0]S_AXI_FMAP_WR_bvalid;
  wire [511:0]S_AXI_FMAP_WR_rdata;
  wire [15:0]S_AXI_FMAP_WR_rid;
  wire [0:0]S_AXI_FMAP_WR_rlast;
  wire [0:0]S_AXI_FMAP_WR_rready;
  wire [1:0]S_AXI_FMAP_WR_rresp;
  wire [0:0]S_AXI_FMAP_WR_rvalid;
  wire [511:0]S_AXI_FMAP_WR_wdata;
  wire [0:0]S_AXI_FMAP_WR_wlast;
  wire [0:0]S_AXI_FMAP_WR_wready;
  wire [63:0]S_AXI_FMAP_WR_wstrb;
  wire [0:0]S_AXI_FMAP_WR_wvalid;
  wire [63:0]S_AXI_WGT_araddr;
  wire [1:0]S_AXI_WGT_arburst;
  wire [3:0]S_AXI_WGT_arcache;
  wire [15:0]S_AXI_WGT_arid;
  wire [7:0]S_AXI_WGT_arlen;
  wire [0:0]S_AXI_WGT_arlock;
  wire [2:0]S_AXI_WGT_arprot;
  wire [3:0]S_AXI_WGT_arqos;
  wire [0:0]S_AXI_WGT_arready;
  wire [3:0]S_AXI_WGT_arregion;
  wire [2:0]S_AXI_WGT_arsize;
  wire [0:0]S_AXI_WGT_arvalid;
  wire [63:0]S_AXI_WGT_awaddr;
  wire [1:0]S_AXI_WGT_awburst;
  wire [3:0]S_AXI_WGT_awcache;
  wire [15:0]S_AXI_WGT_awid;
  wire [7:0]S_AXI_WGT_awlen;
  wire [0:0]S_AXI_WGT_awlock;
  wire [2:0]S_AXI_WGT_awprot;
  wire [3:0]S_AXI_WGT_awqos;
  wire [0:0]S_AXI_WGT_awready;
  wire [3:0]S_AXI_WGT_awregion;
  wire [2:0]S_AXI_WGT_awsize;
  wire [0:0]S_AXI_WGT_awvalid;
  wire [15:0]S_AXI_WGT_bid;
  wire [0:0]S_AXI_WGT_bready;
  wire [1:0]S_AXI_WGT_bresp;
  wire [0:0]S_AXI_WGT_bvalid;
  wire [511:0]S_AXI_WGT_rdata;
  wire [15:0]S_AXI_WGT_rid;
  wire [0:0]S_AXI_WGT_rlast;
  wire [0:0]S_AXI_WGT_rready;
  wire [1:0]S_AXI_WGT_rresp;
  wire [0:0]S_AXI_WGT_rvalid;
  wire [511:0]S_AXI_WGT_wdata;
  wire [0:0]S_AXI_WGT_wlast;
  wire [0:0]S_AXI_WGT_wready;
  wire [63:0]S_AXI_WGT_wstrb;
  wire [0:0]S_AXI_WGT_wvalid;
  wire [0:0]ddr4_dimm1_act_n;
  wire [16:0]ddr4_dimm1_adr;
  wire [1:0]ddr4_dimm1_ba;
  wire [1:0]ddr4_dimm1_bg;
  wire [0:0]ddr4_dimm1_ck_c;
  wire [0:0]ddr4_dimm1_ck_t;
  wire [0:0]ddr4_dimm1_cke;
  wire [0:0]ddr4_dimm1_cs_n;
  wire [7:0]ddr4_dimm1_dm_n;
  wire [63:0]ddr4_dimm1_dq;
  wire [7:0]ddr4_dimm1_dqs_c;
  wire [7:0]ddr4_dimm1_dqs_t;
  wire [0:0]ddr4_dimm1_odt;
  wire [0:0]ddr4_dimm1_reset_n;
  wire pl_clk0;

  vck190_noc_ddr_bd vck190_noc_ddr_bd_i
       (.S_AXI_FMAP_RD_araddr(S_AXI_FMAP_RD_araddr),
        .S_AXI_FMAP_RD_arburst(S_AXI_FMAP_RD_arburst),
        .S_AXI_FMAP_RD_arcache(S_AXI_FMAP_RD_arcache),
        .S_AXI_FMAP_RD_arid(S_AXI_FMAP_RD_arid),
        .S_AXI_FMAP_RD_arlen(S_AXI_FMAP_RD_arlen),
        .S_AXI_FMAP_RD_arlock(S_AXI_FMAP_RD_arlock),
        .S_AXI_FMAP_RD_arprot(S_AXI_FMAP_RD_arprot),
        .S_AXI_FMAP_RD_arqos(S_AXI_FMAP_RD_arqos),
        .S_AXI_FMAP_RD_arready(S_AXI_FMAP_RD_arready),
        .S_AXI_FMAP_RD_arregion(S_AXI_FMAP_RD_arregion),
        .S_AXI_FMAP_RD_arsize(S_AXI_FMAP_RD_arsize),
        .S_AXI_FMAP_RD_arvalid(S_AXI_FMAP_RD_arvalid),
        .S_AXI_FMAP_RD_awaddr(S_AXI_FMAP_RD_awaddr),
        .S_AXI_FMAP_RD_awburst(S_AXI_FMAP_RD_awburst),
        .S_AXI_FMAP_RD_awcache(S_AXI_FMAP_RD_awcache),
        .S_AXI_FMAP_RD_awid(S_AXI_FMAP_RD_awid),
        .S_AXI_FMAP_RD_awlen(S_AXI_FMAP_RD_awlen),
        .S_AXI_FMAP_RD_awlock(S_AXI_FMAP_RD_awlock),
        .S_AXI_FMAP_RD_awprot(S_AXI_FMAP_RD_awprot),
        .S_AXI_FMAP_RD_awqos(S_AXI_FMAP_RD_awqos),
        .S_AXI_FMAP_RD_awready(S_AXI_FMAP_RD_awready),
        .S_AXI_FMAP_RD_awregion(S_AXI_FMAP_RD_awregion),
        .S_AXI_FMAP_RD_awsize(S_AXI_FMAP_RD_awsize),
        .S_AXI_FMAP_RD_awvalid(S_AXI_FMAP_RD_awvalid),
        .S_AXI_FMAP_RD_bid(S_AXI_FMAP_RD_bid),
        .S_AXI_FMAP_RD_bready(S_AXI_FMAP_RD_bready),
        .S_AXI_FMAP_RD_bresp(S_AXI_FMAP_RD_bresp),
        .S_AXI_FMAP_RD_bvalid(S_AXI_FMAP_RD_bvalid),
        .S_AXI_FMAP_RD_rdata(S_AXI_FMAP_RD_rdata),
        .S_AXI_FMAP_RD_rid(S_AXI_FMAP_RD_rid),
        .S_AXI_FMAP_RD_rlast(S_AXI_FMAP_RD_rlast),
        .S_AXI_FMAP_RD_rready(S_AXI_FMAP_RD_rready),
        .S_AXI_FMAP_RD_rresp(S_AXI_FMAP_RD_rresp),
        .S_AXI_FMAP_RD_rvalid(S_AXI_FMAP_RD_rvalid),
        .S_AXI_FMAP_RD_wdata(S_AXI_FMAP_RD_wdata),
        .S_AXI_FMAP_RD_wlast(S_AXI_FMAP_RD_wlast),
        .S_AXI_FMAP_RD_wready(S_AXI_FMAP_RD_wready),
        .S_AXI_FMAP_RD_wstrb(S_AXI_FMAP_RD_wstrb),
        .S_AXI_FMAP_RD_wvalid(S_AXI_FMAP_RD_wvalid),
        .S_AXI_FMAP_WR_araddr(S_AXI_FMAP_WR_araddr),
        .S_AXI_FMAP_WR_arburst(S_AXI_FMAP_WR_arburst),
        .S_AXI_FMAP_WR_arcache(S_AXI_FMAP_WR_arcache),
        .S_AXI_FMAP_WR_arid(S_AXI_FMAP_WR_arid),
        .S_AXI_FMAP_WR_arlen(S_AXI_FMAP_WR_arlen),
        .S_AXI_FMAP_WR_arlock(S_AXI_FMAP_WR_arlock),
        .S_AXI_FMAP_WR_arprot(S_AXI_FMAP_WR_arprot),
        .S_AXI_FMAP_WR_arqos(S_AXI_FMAP_WR_arqos),
        .S_AXI_FMAP_WR_arready(S_AXI_FMAP_WR_arready),
        .S_AXI_FMAP_WR_arregion(S_AXI_FMAP_WR_arregion),
        .S_AXI_FMAP_WR_arsize(S_AXI_FMAP_WR_arsize),
        .S_AXI_FMAP_WR_arvalid(S_AXI_FMAP_WR_arvalid),
        .S_AXI_FMAP_WR_awaddr(S_AXI_FMAP_WR_awaddr),
        .S_AXI_FMAP_WR_awburst(S_AXI_FMAP_WR_awburst),
        .S_AXI_FMAP_WR_awcache(S_AXI_FMAP_WR_awcache),
        .S_AXI_FMAP_WR_awid(S_AXI_FMAP_WR_awid),
        .S_AXI_FMAP_WR_awlen(S_AXI_FMAP_WR_awlen),
        .S_AXI_FMAP_WR_awlock(S_AXI_FMAP_WR_awlock),
        .S_AXI_FMAP_WR_awprot(S_AXI_FMAP_WR_awprot),
        .S_AXI_FMAP_WR_awqos(S_AXI_FMAP_WR_awqos),
        .S_AXI_FMAP_WR_awready(S_AXI_FMAP_WR_awready),
        .S_AXI_FMAP_WR_awregion(S_AXI_FMAP_WR_awregion),
        .S_AXI_FMAP_WR_awsize(S_AXI_FMAP_WR_awsize),
        .S_AXI_FMAP_WR_awvalid(S_AXI_FMAP_WR_awvalid),
        .S_AXI_FMAP_WR_bid(S_AXI_FMAP_WR_bid),
        .S_AXI_FMAP_WR_bready(S_AXI_FMAP_WR_bready),
        .S_AXI_FMAP_WR_bresp(S_AXI_FMAP_WR_bresp),
        .S_AXI_FMAP_WR_bvalid(S_AXI_FMAP_WR_bvalid),
        .S_AXI_FMAP_WR_rdata(S_AXI_FMAP_WR_rdata),
        .S_AXI_FMAP_WR_rid(S_AXI_FMAP_WR_rid),
        .S_AXI_FMAP_WR_rlast(S_AXI_FMAP_WR_rlast),
        .S_AXI_FMAP_WR_rready(S_AXI_FMAP_WR_rready),
        .S_AXI_FMAP_WR_rresp(S_AXI_FMAP_WR_rresp),
        .S_AXI_FMAP_WR_rvalid(S_AXI_FMAP_WR_rvalid),
        .S_AXI_FMAP_WR_wdata(S_AXI_FMAP_WR_wdata),
        .S_AXI_FMAP_WR_wlast(S_AXI_FMAP_WR_wlast),
        .S_AXI_FMAP_WR_wready(S_AXI_FMAP_WR_wready),
        .S_AXI_FMAP_WR_wstrb(S_AXI_FMAP_WR_wstrb),
        .S_AXI_FMAP_WR_wvalid(S_AXI_FMAP_WR_wvalid),
        .S_AXI_WGT_araddr(S_AXI_WGT_araddr),
        .S_AXI_WGT_arburst(S_AXI_WGT_arburst),
        .S_AXI_WGT_arcache(S_AXI_WGT_arcache),
        .S_AXI_WGT_arid(S_AXI_WGT_arid),
        .S_AXI_WGT_arlen(S_AXI_WGT_arlen),
        .S_AXI_WGT_arlock(S_AXI_WGT_arlock),
        .S_AXI_WGT_arprot(S_AXI_WGT_arprot),
        .S_AXI_WGT_arqos(S_AXI_WGT_arqos),
        .S_AXI_WGT_arready(S_AXI_WGT_arready),
        .S_AXI_WGT_arregion(S_AXI_WGT_arregion),
        .S_AXI_WGT_arsize(S_AXI_WGT_arsize),
        .S_AXI_WGT_arvalid(S_AXI_WGT_arvalid),
        .S_AXI_WGT_awaddr(S_AXI_WGT_awaddr),
        .S_AXI_WGT_awburst(S_AXI_WGT_awburst),
        .S_AXI_WGT_awcache(S_AXI_WGT_awcache),
        .S_AXI_WGT_awid(S_AXI_WGT_awid),
        .S_AXI_WGT_awlen(S_AXI_WGT_awlen),
        .S_AXI_WGT_awlock(S_AXI_WGT_awlock),
        .S_AXI_WGT_awprot(S_AXI_WGT_awprot),
        .S_AXI_WGT_awqos(S_AXI_WGT_awqos),
        .S_AXI_WGT_awready(S_AXI_WGT_awready),
        .S_AXI_WGT_awregion(S_AXI_WGT_awregion),
        .S_AXI_WGT_awsize(S_AXI_WGT_awsize),
        .S_AXI_WGT_awvalid(S_AXI_WGT_awvalid),
        .S_AXI_WGT_bid(S_AXI_WGT_bid),
        .S_AXI_WGT_bready(S_AXI_WGT_bready),
        .S_AXI_WGT_bresp(S_AXI_WGT_bresp),
        .S_AXI_WGT_bvalid(S_AXI_WGT_bvalid),
        .S_AXI_WGT_rdata(S_AXI_WGT_rdata),
        .S_AXI_WGT_rid(S_AXI_WGT_rid),
        .S_AXI_WGT_rlast(S_AXI_WGT_rlast),
        .S_AXI_WGT_rready(S_AXI_WGT_rready),
        .S_AXI_WGT_rresp(S_AXI_WGT_rresp),
        .S_AXI_WGT_rvalid(S_AXI_WGT_rvalid),
        .S_AXI_WGT_wdata(S_AXI_WGT_wdata),
        .S_AXI_WGT_wlast(S_AXI_WGT_wlast),
        .S_AXI_WGT_wready(S_AXI_WGT_wready),
        .S_AXI_WGT_wstrb(S_AXI_WGT_wstrb),
        .S_AXI_WGT_wvalid(S_AXI_WGT_wvalid),
        .ddr4_dimm1_act_n(ddr4_dimm1_act_n),
        .ddr4_dimm1_adr(ddr4_dimm1_adr),
        .ddr4_dimm1_ba(ddr4_dimm1_ba),
        .ddr4_dimm1_bg(ddr4_dimm1_bg),
        .ddr4_dimm1_ck_c(ddr4_dimm1_ck_c),
        .ddr4_dimm1_ck_t(ddr4_dimm1_ck_t),
        .ddr4_dimm1_cke(ddr4_dimm1_cke),
        .ddr4_dimm1_cs_n(ddr4_dimm1_cs_n),
        .ddr4_dimm1_dm_n(ddr4_dimm1_dm_n),
        .ddr4_dimm1_dq(ddr4_dimm1_dq),
        .ddr4_dimm1_dqs_c(ddr4_dimm1_dqs_c),
        .ddr4_dimm1_dqs_t(ddr4_dimm1_dqs_t),
        .ddr4_dimm1_odt(ddr4_dimm1_odt),
        .ddr4_dimm1_reset_n(ddr4_dimm1_reset_n),
        .pl_clk0(pl_clk0));
endmodule
