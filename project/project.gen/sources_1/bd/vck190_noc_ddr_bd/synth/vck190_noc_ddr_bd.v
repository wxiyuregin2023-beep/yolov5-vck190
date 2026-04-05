//Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
//--------------------------------------------------------------------------------
//Tool Version: Vivado v.2022.2 (win64) Build 3671981 Fri Oct 14 05:00:03 MDT 2022
//Date        : Thu Mar 26 14:42:35 2026
//Host        : DESKTOP-ISTDRED running 64-bit major release  (build 9200)
//Command     : generate_target vck190_noc_ddr_bd.bd
//Design      : vck190_noc_ddr_bd
//Purpose     : IP block netlist
//--------------------------------------------------------------------------------
`timescale 1 ps / 1 ps

(* CORE_GENERATION_INFO = "vck190_noc_ddr_bd,IP_Integrator,{x_ipVendor=xilinx.com,x_ipLibrary=BlockDiagram,x_ipName=vck190_noc_ddr_bd,x_ipVersion=1.00.a,x_ipLanguage=VERILOG,numBlks=1,numReposBlks=1,numNonXlnxBlks=0,numHierBlks=0,maxHierDepth=0,numSysgenBlks=0,numHlsBlks=0,numHdlrefBlks=0,numPkgbdBlks=0,bdsource=USER,synth_mode=OOC_per_IP}" *) (* HW_HANDOFF = "vck190_noc_ddr_bd.hwdef" *) 
module vck190_noc_ddr_bd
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
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_RD ARADDR" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME S_AXI_FMAP_RD, ADDR_WIDTH 64, ARUSER_WIDTH 0, AWUSER_WIDTH 0, BUSER_WIDTH 0, CLK_DOMAIN vck190_noc_ddr_bd_pl_clk0, DATA_WIDTH 512, FREQ_HZ 200000000, HAS_BRESP 1, HAS_BURST 1, HAS_CACHE 1, HAS_LOCK 1, HAS_PROT 1, HAS_QOS 1, HAS_REGION 1, HAS_RRESP 1, HAS_WSTRB 1, ID_WIDTH 16, INSERT_VIP 0, MAX_BURST_LENGTH 256, NUM_READ_OUTSTANDING 1, NUM_READ_THREADS 1, NUM_WRITE_OUTSTANDING 1, NUM_WRITE_THREADS 1, PHASE 0.0, PROTOCOL AXI4, READ_WRITE_MODE READ_WRITE, RUSER_BITS_PER_BYTE 0, RUSER_WIDTH 0, SUPPORTS_NARROW_BURST 1, WUSER_BITS_PER_BYTE 0, WUSER_WIDTH 0" *) input [63:0]S_AXI_FMAP_RD_araddr;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_RD ARBURST" *) input [1:0]S_AXI_FMAP_RD_arburst;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_RD ARCACHE" *) input [3:0]S_AXI_FMAP_RD_arcache;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_RD ARID" *) input [15:0]S_AXI_FMAP_RD_arid;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_RD ARLEN" *) input [7:0]S_AXI_FMAP_RD_arlen;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_RD ARLOCK" *) input [0:0]S_AXI_FMAP_RD_arlock;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_RD ARPROT" *) input [2:0]S_AXI_FMAP_RD_arprot;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_RD ARQOS" *) input [3:0]S_AXI_FMAP_RD_arqos;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_RD ARREADY" *) output [0:0]S_AXI_FMAP_RD_arready;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_RD ARREGION" *) input [3:0]S_AXI_FMAP_RD_arregion;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_RD ARSIZE" *) input [2:0]S_AXI_FMAP_RD_arsize;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_RD ARVALID" *) input [0:0]S_AXI_FMAP_RD_arvalid;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_RD AWADDR" *) input [63:0]S_AXI_FMAP_RD_awaddr;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_RD AWBURST" *) input [1:0]S_AXI_FMAP_RD_awburst;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_RD AWCACHE" *) input [3:0]S_AXI_FMAP_RD_awcache;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_RD AWID" *) input [15:0]S_AXI_FMAP_RD_awid;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_RD AWLEN" *) input [7:0]S_AXI_FMAP_RD_awlen;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_RD AWLOCK" *) input [0:0]S_AXI_FMAP_RD_awlock;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_RD AWPROT" *) input [2:0]S_AXI_FMAP_RD_awprot;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_RD AWQOS" *) input [3:0]S_AXI_FMAP_RD_awqos;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_RD AWREADY" *) output [0:0]S_AXI_FMAP_RD_awready;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_RD AWREGION" *) input [3:0]S_AXI_FMAP_RD_awregion;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_RD AWSIZE" *) input [2:0]S_AXI_FMAP_RD_awsize;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_RD AWVALID" *) input [0:0]S_AXI_FMAP_RD_awvalid;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_RD BID" *) output [15:0]S_AXI_FMAP_RD_bid;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_RD BREADY" *) input [0:0]S_AXI_FMAP_RD_bready;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_RD BRESP" *) output [1:0]S_AXI_FMAP_RD_bresp;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_RD BVALID" *) output [0:0]S_AXI_FMAP_RD_bvalid;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_RD RDATA" *) output [511:0]S_AXI_FMAP_RD_rdata;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_RD RID" *) output [15:0]S_AXI_FMAP_RD_rid;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_RD RLAST" *) output [0:0]S_AXI_FMAP_RD_rlast;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_RD RREADY" *) input [0:0]S_AXI_FMAP_RD_rready;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_RD RRESP" *) output [1:0]S_AXI_FMAP_RD_rresp;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_RD RVALID" *) output [0:0]S_AXI_FMAP_RD_rvalid;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_RD WDATA" *) input [511:0]S_AXI_FMAP_RD_wdata;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_RD WLAST" *) input [0:0]S_AXI_FMAP_RD_wlast;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_RD WREADY" *) output [0:0]S_AXI_FMAP_RD_wready;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_RD WSTRB" *) input [63:0]S_AXI_FMAP_RD_wstrb;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_RD WVALID" *) input [0:0]S_AXI_FMAP_RD_wvalid;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_WR ARADDR" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME S_AXI_FMAP_WR, ADDR_WIDTH 64, ARUSER_WIDTH 0, AWUSER_WIDTH 0, BUSER_WIDTH 0, CLK_DOMAIN vck190_noc_ddr_bd_pl_clk0, DATA_WIDTH 512, FREQ_HZ 200000000, HAS_BRESP 1, HAS_BURST 1, HAS_CACHE 1, HAS_LOCK 1, HAS_PROT 1, HAS_QOS 1, HAS_REGION 1, HAS_RRESP 1, HAS_WSTRB 1, ID_WIDTH 16, INSERT_VIP 0, MAX_BURST_LENGTH 256, NUM_READ_OUTSTANDING 1, NUM_READ_THREADS 1, NUM_WRITE_OUTSTANDING 1, NUM_WRITE_THREADS 1, PHASE 0.0, PROTOCOL AXI4, READ_WRITE_MODE READ_WRITE, RUSER_BITS_PER_BYTE 0, RUSER_WIDTH 0, SUPPORTS_NARROW_BURST 1, WUSER_BITS_PER_BYTE 0, WUSER_WIDTH 0" *) input [63:0]S_AXI_FMAP_WR_araddr;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_WR ARBURST" *) input [1:0]S_AXI_FMAP_WR_arburst;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_WR ARCACHE" *) input [3:0]S_AXI_FMAP_WR_arcache;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_WR ARID" *) input [15:0]S_AXI_FMAP_WR_arid;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_WR ARLEN" *) input [7:0]S_AXI_FMAP_WR_arlen;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_WR ARLOCK" *) input [0:0]S_AXI_FMAP_WR_arlock;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_WR ARPROT" *) input [2:0]S_AXI_FMAP_WR_arprot;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_WR ARQOS" *) input [3:0]S_AXI_FMAP_WR_arqos;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_WR ARREADY" *) output [0:0]S_AXI_FMAP_WR_arready;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_WR ARREGION" *) input [3:0]S_AXI_FMAP_WR_arregion;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_WR ARSIZE" *) input [2:0]S_AXI_FMAP_WR_arsize;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_WR ARVALID" *) input [0:0]S_AXI_FMAP_WR_arvalid;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_WR AWADDR" *) input [63:0]S_AXI_FMAP_WR_awaddr;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_WR AWBURST" *) input [1:0]S_AXI_FMAP_WR_awburst;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_WR AWCACHE" *) input [3:0]S_AXI_FMAP_WR_awcache;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_WR AWID" *) input [15:0]S_AXI_FMAP_WR_awid;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_WR AWLEN" *) input [7:0]S_AXI_FMAP_WR_awlen;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_WR AWLOCK" *) input [0:0]S_AXI_FMAP_WR_awlock;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_WR AWPROT" *) input [2:0]S_AXI_FMAP_WR_awprot;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_WR AWQOS" *) input [3:0]S_AXI_FMAP_WR_awqos;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_WR AWREADY" *) output [0:0]S_AXI_FMAP_WR_awready;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_WR AWREGION" *) input [3:0]S_AXI_FMAP_WR_awregion;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_WR AWSIZE" *) input [2:0]S_AXI_FMAP_WR_awsize;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_WR AWVALID" *) input [0:0]S_AXI_FMAP_WR_awvalid;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_WR BID" *) output [15:0]S_AXI_FMAP_WR_bid;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_WR BREADY" *) input [0:0]S_AXI_FMAP_WR_bready;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_WR BRESP" *) output [1:0]S_AXI_FMAP_WR_bresp;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_WR BVALID" *) output [0:0]S_AXI_FMAP_WR_bvalid;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_WR RDATA" *) output [511:0]S_AXI_FMAP_WR_rdata;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_WR RID" *) output [15:0]S_AXI_FMAP_WR_rid;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_WR RLAST" *) output [0:0]S_AXI_FMAP_WR_rlast;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_WR RREADY" *) input [0:0]S_AXI_FMAP_WR_rready;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_WR RRESP" *) output [1:0]S_AXI_FMAP_WR_rresp;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_WR RVALID" *) output [0:0]S_AXI_FMAP_WR_rvalid;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_WR WDATA" *) input [511:0]S_AXI_FMAP_WR_wdata;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_WR WLAST" *) input [0:0]S_AXI_FMAP_WR_wlast;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_WR WREADY" *) output [0:0]S_AXI_FMAP_WR_wready;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_WR WSTRB" *) input [63:0]S_AXI_FMAP_WR_wstrb;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_FMAP_WR WVALID" *) input [0:0]S_AXI_FMAP_WR_wvalid;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_WGT ARADDR" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME S_AXI_WGT, ADDR_WIDTH 64, ARUSER_WIDTH 0, AWUSER_WIDTH 0, BUSER_WIDTH 0, CLK_DOMAIN vck190_noc_ddr_bd_pl_clk0, DATA_WIDTH 512, FREQ_HZ 200000000, HAS_BRESP 1, HAS_BURST 1, HAS_CACHE 1, HAS_LOCK 1, HAS_PROT 1, HAS_QOS 1, HAS_REGION 1, HAS_RRESP 1, HAS_WSTRB 1, ID_WIDTH 16, INSERT_VIP 0, MAX_BURST_LENGTH 256, NUM_READ_OUTSTANDING 1, NUM_READ_THREADS 1, NUM_WRITE_OUTSTANDING 1, NUM_WRITE_THREADS 1, PHASE 0.0, PROTOCOL AXI4, READ_WRITE_MODE READ_WRITE, RUSER_BITS_PER_BYTE 0, RUSER_WIDTH 0, SUPPORTS_NARROW_BURST 1, WUSER_BITS_PER_BYTE 0, WUSER_WIDTH 0" *) input [63:0]S_AXI_WGT_araddr;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_WGT ARBURST" *) input [1:0]S_AXI_WGT_arburst;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_WGT ARCACHE" *) input [3:0]S_AXI_WGT_arcache;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_WGT ARID" *) input [15:0]S_AXI_WGT_arid;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_WGT ARLEN" *) input [7:0]S_AXI_WGT_arlen;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_WGT ARLOCK" *) input [0:0]S_AXI_WGT_arlock;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_WGT ARPROT" *) input [2:0]S_AXI_WGT_arprot;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_WGT ARQOS" *) input [3:0]S_AXI_WGT_arqos;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_WGT ARREADY" *) output [0:0]S_AXI_WGT_arready;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_WGT ARREGION" *) input [3:0]S_AXI_WGT_arregion;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_WGT ARSIZE" *) input [2:0]S_AXI_WGT_arsize;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_WGT ARVALID" *) input [0:0]S_AXI_WGT_arvalid;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_WGT AWADDR" *) input [63:0]S_AXI_WGT_awaddr;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_WGT AWBURST" *) input [1:0]S_AXI_WGT_awburst;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_WGT AWCACHE" *) input [3:0]S_AXI_WGT_awcache;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_WGT AWID" *) input [15:0]S_AXI_WGT_awid;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_WGT AWLEN" *) input [7:0]S_AXI_WGT_awlen;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_WGT AWLOCK" *) input [0:0]S_AXI_WGT_awlock;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_WGT AWPROT" *) input [2:0]S_AXI_WGT_awprot;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_WGT AWQOS" *) input [3:0]S_AXI_WGT_awqos;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_WGT AWREADY" *) output [0:0]S_AXI_WGT_awready;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_WGT AWREGION" *) input [3:0]S_AXI_WGT_awregion;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_WGT AWSIZE" *) input [2:0]S_AXI_WGT_awsize;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_WGT AWVALID" *) input [0:0]S_AXI_WGT_awvalid;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_WGT BID" *) output [15:0]S_AXI_WGT_bid;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_WGT BREADY" *) input [0:0]S_AXI_WGT_bready;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_WGT BRESP" *) output [1:0]S_AXI_WGT_bresp;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_WGT BVALID" *) output [0:0]S_AXI_WGT_bvalid;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_WGT RDATA" *) output [511:0]S_AXI_WGT_rdata;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_WGT RID" *) output [15:0]S_AXI_WGT_rid;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_WGT RLAST" *) output [0:0]S_AXI_WGT_rlast;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_WGT RREADY" *) input [0:0]S_AXI_WGT_rready;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_WGT RRESP" *) output [1:0]S_AXI_WGT_rresp;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_WGT RVALID" *) output [0:0]S_AXI_WGT_rvalid;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_WGT WDATA" *) input [511:0]S_AXI_WGT_wdata;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_WGT WLAST" *) input [0:0]S_AXI_WGT_wlast;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_WGT WREADY" *) output [0:0]S_AXI_WGT_wready;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_WGT WSTRB" *) input [63:0]S_AXI_WGT_wstrb;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI_WGT WVALID" *) input [0:0]S_AXI_WGT_wvalid;
  (* X_INTERFACE_INFO = "xilinx.com:interface:ddr4:1.0 ddr4_dimm1 ACT_N" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME ddr4_dimm1, AXI_ARBITRATION_SCHEME TDM, BURST_LENGTH 8, CAN_DEBUG false, CAS_LATENCY 11, CAS_WRITE_LATENCY 11, CS_ENABLED true, DATA_MASK_ENABLED true, DATA_WIDTH 8, MEMORY_TYPE COMPONENTS, MEM_ADDR_MAP ROW_COLUMN_BANK, SLOT Single, TIMEPERIOD_PS 1250" *) output [0:0]ddr4_dimm1_act_n;
  (* X_INTERFACE_INFO = "xilinx.com:interface:ddr4:1.0 ddr4_dimm1 ADR" *) output [16:0]ddr4_dimm1_adr;
  (* X_INTERFACE_INFO = "xilinx.com:interface:ddr4:1.0 ddr4_dimm1 BA" *) output [1:0]ddr4_dimm1_ba;
  (* X_INTERFACE_INFO = "xilinx.com:interface:ddr4:1.0 ddr4_dimm1 BG" *) output [1:0]ddr4_dimm1_bg;
  (* X_INTERFACE_INFO = "xilinx.com:interface:ddr4:1.0 ddr4_dimm1 CK_C" *) output [0:0]ddr4_dimm1_ck_c;
  (* X_INTERFACE_INFO = "xilinx.com:interface:ddr4:1.0 ddr4_dimm1 CK_T" *) output [0:0]ddr4_dimm1_ck_t;
  (* X_INTERFACE_INFO = "xilinx.com:interface:ddr4:1.0 ddr4_dimm1 CKE" *) output [0:0]ddr4_dimm1_cke;
  (* X_INTERFACE_INFO = "xilinx.com:interface:ddr4:1.0 ddr4_dimm1 CS_N" *) output [0:0]ddr4_dimm1_cs_n;
  (* X_INTERFACE_INFO = "xilinx.com:interface:ddr4:1.0 ddr4_dimm1 DM_N" *) inout [7:0]ddr4_dimm1_dm_n;
  (* X_INTERFACE_INFO = "xilinx.com:interface:ddr4:1.0 ddr4_dimm1 DQ" *) inout [63:0]ddr4_dimm1_dq;
  (* X_INTERFACE_INFO = "xilinx.com:interface:ddr4:1.0 ddr4_dimm1 DQS_C" *) inout [7:0]ddr4_dimm1_dqs_c;
  (* X_INTERFACE_INFO = "xilinx.com:interface:ddr4:1.0 ddr4_dimm1 DQS_T" *) inout [7:0]ddr4_dimm1_dqs_t;
  (* X_INTERFACE_INFO = "xilinx.com:interface:ddr4:1.0 ddr4_dimm1 ODT" *) output [0:0]ddr4_dimm1_odt;
  (* X_INTERFACE_INFO = "xilinx.com:interface:ddr4:1.0 ddr4_dimm1 RESET_N" *) output [0:0]ddr4_dimm1_reset_n;
  (* X_INTERFACE_INFO = "xilinx.com:signal:clock:1.0 CLK.PL_CLK0 CLK" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME CLK.PL_CLK0, ASSOCIATED_BUSIF S_AXI_WGT:S_AXI_FMAP_RD:S_AXI_FMAP_WR, ASSOCIATED_RESET pl_resetn0, CLK_DOMAIN vck190_noc_ddr_bd_pl_clk0, FREQ_HZ 200000000, FREQ_TOLERANCE_HZ 0, INSERT_VIP 0, PHASE 0.0" *) input pl_clk0;

  wire [63:0]S_AXI_FMAP_RD_1_ARADDR;
  wire [1:0]S_AXI_FMAP_RD_1_ARBURST;
  wire [3:0]S_AXI_FMAP_RD_1_ARCACHE;
  wire [15:0]S_AXI_FMAP_RD_1_ARID;
  wire [7:0]S_AXI_FMAP_RD_1_ARLEN;
  wire [0:0]S_AXI_FMAP_RD_1_ARLOCK;
  wire [2:0]S_AXI_FMAP_RD_1_ARPROT;
  wire [3:0]S_AXI_FMAP_RD_1_ARQOS;
  wire [0:0]S_AXI_FMAP_RD_1_ARREADY;
  wire [3:0]S_AXI_FMAP_RD_1_ARREGION;
  wire [2:0]S_AXI_FMAP_RD_1_ARSIZE;
  wire [0:0]S_AXI_FMAP_RD_1_ARVALID;
  wire [63:0]S_AXI_FMAP_RD_1_AWADDR;
  wire [1:0]S_AXI_FMAP_RD_1_AWBURST;
  wire [3:0]S_AXI_FMAP_RD_1_AWCACHE;
  wire [15:0]S_AXI_FMAP_RD_1_AWID;
  wire [7:0]S_AXI_FMAP_RD_1_AWLEN;
  wire [0:0]S_AXI_FMAP_RD_1_AWLOCK;
  wire [2:0]S_AXI_FMAP_RD_1_AWPROT;
  wire [3:0]S_AXI_FMAP_RD_1_AWQOS;
  wire [0:0]S_AXI_FMAP_RD_1_AWREADY;
  wire [3:0]S_AXI_FMAP_RD_1_AWREGION;
  wire [2:0]S_AXI_FMAP_RD_1_AWSIZE;
  wire [0:0]S_AXI_FMAP_RD_1_AWVALID;
  wire [15:0]S_AXI_FMAP_RD_1_BID;
  wire [0:0]S_AXI_FMAP_RD_1_BREADY;
  wire [1:0]S_AXI_FMAP_RD_1_BRESP;
  wire [0:0]S_AXI_FMAP_RD_1_BVALID;
  wire [511:0]S_AXI_FMAP_RD_1_RDATA;
  wire [15:0]S_AXI_FMAP_RD_1_RID;
  wire [0:0]S_AXI_FMAP_RD_1_RLAST;
  wire [0:0]S_AXI_FMAP_RD_1_RREADY;
  wire [1:0]S_AXI_FMAP_RD_1_RRESP;
  wire [0:0]S_AXI_FMAP_RD_1_RVALID;
  wire [511:0]S_AXI_FMAP_RD_1_WDATA;
  wire [0:0]S_AXI_FMAP_RD_1_WLAST;
  wire [0:0]S_AXI_FMAP_RD_1_WREADY;
  wire [63:0]S_AXI_FMAP_RD_1_WSTRB;
  wire [0:0]S_AXI_FMAP_RD_1_WVALID;
  wire [63:0]S_AXI_FMAP_WR_1_ARADDR;
  wire [1:0]S_AXI_FMAP_WR_1_ARBURST;
  wire [3:0]S_AXI_FMAP_WR_1_ARCACHE;
  wire [15:0]S_AXI_FMAP_WR_1_ARID;
  wire [7:0]S_AXI_FMAP_WR_1_ARLEN;
  wire [0:0]S_AXI_FMAP_WR_1_ARLOCK;
  wire [2:0]S_AXI_FMAP_WR_1_ARPROT;
  wire [3:0]S_AXI_FMAP_WR_1_ARQOS;
  wire [0:0]S_AXI_FMAP_WR_1_ARREADY;
  wire [3:0]S_AXI_FMAP_WR_1_ARREGION;
  wire [2:0]S_AXI_FMAP_WR_1_ARSIZE;
  wire [0:0]S_AXI_FMAP_WR_1_ARVALID;
  wire [63:0]S_AXI_FMAP_WR_1_AWADDR;
  wire [1:0]S_AXI_FMAP_WR_1_AWBURST;
  wire [3:0]S_AXI_FMAP_WR_1_AWCACHE;
  wire [15:0]S_AXI_FMAP_WR_1_AWID;
  wire [7:0]S_AXI_FMAP_WR_1_AWLEN;
  wire [0:0]S_AXI_FMAP_WR_1_AWLOCK;
  wire [2:0]S_AXI_FMAP_WR_1_AWPROT;
  wire [3:0]S_AXI_FMAP_WR_1_AWQOS;
  wire [0:0]S_AXI_FMAP_WR_1_AWREADY;
  wire [3:0]S_AXI_FMAP_WR_1_AWREGION;
  wire [2:0]S_AXI_FMAP_WR_1_AWSIZE;
  wire [0:0]S_AXI_FMAP_WR_1_AWVALID;
  wire [15:0]S_AXI_FMAP_WR_1_BID;
  wire [0:0]S_AXI_FMAP_WR_1_BREADY;
  wire [1:0]S_AXI_FMAP_WR_1_BRESP;
  wire [0:0]S_AXI_FMAP_WR_1_BVALID;
  wire [511:0]S_AXI_FMAP_WR_1_RDATA;
  wire [15:0]S_AXI_FMAP_WR_1_RID;
  wire [0:0]S_AXI_FMAP_WR_1_RLAST;
  wire [0:0]S_AXI_FMAP_WR_1_RREADY;
  wire [1:0]S_AXI_FMAP_WR_1_RRESP;
  wire [0:0]S_AXI_FMAP_WR_1_RVALID;
  wire [511:0]S_AXI_FMAP_WR_1_WDATA;
  wire [0:0]S_AXI_FMAP_WR_1_WLAST;
  wire [0:0]S_AXI_FMAP_WR_1_WREADY;
  wire [63:0]S_AXI_FMAP_WR_1_WSTRB;
  wire [0:0]S_AXI_FMAP_WR_1_WVALID;
  wire [63:0]S_AXI_WGT_1_ARADDR;
  wire [1:0]S_AXI_WGT_1_ARBURST;
  wire [3:0]S_AXI_WGT_1_ARCACHE;
  wire [15:0]S_AXI_WGT_1_ARID;
  wire [7:0]S_AXI_WGT_1_ARLEN;
  wire [0:0]S_AXI_WGT_1_ARLOCK;
  wire [2:0]S_AXI_WGT_1_ARPROT;
  wire [3:0]S_AXI_WGT_1_ARQOS;
  wire [0:0]S_AXI_WGT_1_ARREADY;
  wire [3:0]S_AXI_WGT_1_ARREGION;
  wire [2:0]S_AXI_WGT_1_ARSIZE;
  wire [0:0]S_AXI_WGT_1_ARVALID;
  wire [63:0]S_AXI_WGT_1_AWADDR;
  wire [1:0]S_AXI_WGT_1_AWBURST;
  wire [3:0]S_AXI_WGT_1_AWCACHE;
  wire [15:0]S_AXI_WGT_1_AWID;
  wire [7:0]S_AXI_WGT_1_AWLEN;
  wire [0:0]S_AXI_WGT_1_AWLOCK;
  wire [2:0]S_AXI_WGT_1_AWPROT;
  wire [3:0]S_AXI_WGT_1_AWQOS;
  wire [0:0]S_AXI_WGT_1_AWREADY;
  wire [3:0]S_AXI_WGT_1_AWREGION;
  wire [2:0]S_AXI_WGT_1_AWSIZE;
  wire [0:0]S_AXI_WGT_1_AWVALID;
  wire [15:0]S_AXI_WGT_1_BID;
  wire [0:0]S_AXI_WGT_1_BREADY;
  wire [1:0]S_AXI_WGT_1_BRESP;
  wire [0:0]S_AXI_WGT_1_BVALID;
  wire [511:0]S_AXI_WGT_1_RDATA;
  wire [15:0]S_AXI_WGT_1_RID;
  wire [0:0]S_AXI_WGT_1_RLAST;
  wire [0:0]S_AXI_WGT_1_RREADY;
  wire [1:0]S_AXI_WGT_1_RRESP;
  wire [0:0]S_AXI_WGT_1_RVALID;
  wire [511:0]S_AXI_WGT_1_WDATA;
  wire [0:0]S_AXI_WGT_1_WLAST;
  wire [0:0]S_AXI_WGT_1_WREADY;
  wire [63:0]S_AXI_WGT_1_WSTRB;
  wire [0:0]S_AXI_WGT_1_WVALID;
  wire [0:0]axi_noc_0_CH0_DDR4_0_ACT_N;
  wire [16:0]axi_noc_0_CH0_DDR4_0_ADR;
  wire [1:0]axi_noc_0_CH0_DDR4_0_BA;
  wire [1:0]axi_noc_0_CH0_DDR4_0_BG;
  wire [0:0]axi_noc_0_CH0_DDR4_0_CKE;
  wire [0:0]axi_noc_0_CH0_DDR4_0_CK_C;
  wire [0:0]axi_noc_0_CH0_DDR4_0_CK_T;
  wire [0:0]axi_noc_0_CH0_DDR4_0_CS_N;
  wire [7:0]axi_noc_0_CH0_DDR4_0_DM_N;
  wire [63:0]axi_noc_0_CH0_DDR4_0_DQ;
  wire [7:0]axi_noc_0_CH0_DDR4_0_DQS_C;
  wire [7:0]axi_noc_0_CH0_DDR4_0_DQS_T;
  wire [0:0]axi_noc_0_CH0_DDR4_0_ODT;
  wire [0:0]axi_noc_0_CH0_DDR4_0_RESET_N;
  wire pl_clk0_1;

  assign S_AXI_FMAP_RD_1_ARADDR = S_AXI_FMAP_RD_araddr[63:0];
  assign S_AXI_FMAP_RD_1_ARBURST = S_AXI_FMAP_RD_arburst[1:0];
  assign S_AXI_FMAP_RD_1_ARCACHE = S_AXI_FMAP_RD_arcache[3:0];
  assign S_AXI_FMAP_RD_1_ARID = S_AXI_FMAP_RD_arid[15:0];
  assign S_AXI_FMAP_RD_1_ARLEN = S_AXI_FMAP_RD_arlen[7:0];
  assign S_AXI_FMAP_RD_1_ARLOCK = S_AXI_FMAP_RD_arlock[0];
  assign S_AXI_FMAP_RD_1_ARPROT = S_AXI_FMAP_RD_arprot[2:0];
  assign S_AXI_FMAP_RD_1_ARQOS = S_AXI_FMAP_RD_arqos[3:0];
  assign S_AXI_FMAP_RD_1_ARREGION = S_AXI_FMAP_RD_arregion[3:0];
  assign S_AXI_FMAP_RD_1_ARSIZE = S_AXI_FMAP_RD_arsize[2:0];
  assign S_AXI_FMAP_RD_1_ARVALID = S_AXI_FMAP_RD_arvalid[0];
  assign S_AXI_FMAP_RD_1_AWADDR = S_AXI_FMAP_RD_awaddr[63:0];
  assign S_AXI_FMAP_RD_1_AWBURST = S_AXI_FMAP_RD_awburst[1:0];
  assign S_AXI_FMAP_RD_1_AWCACHE = S_AXI_FMAP_RD_awcache[3:0];
  assign S_AXI_FMAP_RD_1_AWID = S_AXI_FMAP_RD_awid[15:0];
  assign S_AXI_FMAP_RD_1_AWLEN = S_AXI_FMAP_RD_awlen[7:0];
  assign S_AXI_FMAP_RD_1_AWLOCK = S_AXI_FMAP_RD_awlock[0];
  assign S_AXI_FMAP_RD_1_AWPROT = S_AXI_FMAP_RD_awprot[2:0];
  assign S_AXI_FMAP_RD_1_AWQOS = S_AXI_FMAP_RD_awqos[3:0];
  assign S_AXI_FMAP_RD_1_AWREGION = S_AXI_FMAP_RD_awregion[3:0];
  assign S_AXI_FMAP_RD_1_AWSIZE = S_AXI_FMAP_RD_awsize[2:0];
  assign S_AXI_FMAP_RD_1_AWVALID = S_AXI_FMAP_RD_awvalid[0];
  assign S_AXI_FMAP_RD_1_BREADY = S_AXI_FMAP_RD_bready[0];
  assign S_AXI_FMAP_RD_1_RREADY = S_AXI_FMAP_RD_rready[0];
  assign S_AXI_FMAP_RD_1_WDATA = S_AXI_FMAP_RD_wdata[511:0];
  assign S_AXI_FMAP_RD_1_WLAST = S_AXI_FMAP_RD_wlast[0];
  assign S_AXI_FMAP_RD_1_WSTRB = S_AXI_FMAP_RD_wstrb[63:0];
  assign S_AXI_FMAP_RD_1_WVALID = S_AXI_FMAP_RD_wvalid[0];
  assign S_AXI_FMAP_RD_arready[0] = S_AXI_FMAP_RD_1_ARREADY;
  assign S_AXI_FMAP_RD_awready[0] = S_AXI_FMAP_RD_1_AWREADY;
  assign S_AXI_FMAP_RD_bid[15:0] = S_AXI_FMAP_RD_1_BID;
  assign S_AXI_FMAP_RD_bresp[1:0] = S_AXI_FMAP_RD_1_BRESP;
  assign S_AXI_FMAP_RD_bvalid[0] = S_AXI_FMAP_RD_1_BVALID;
  assign S_AXI_FMAP_RD_rdata[511:0] = S_AXI_FMAP_RD_1_RDATA;
  assign S_AXI_FMAP_RD_rid[15:0] = S_AXI_FMAP_RD_1_RID;
  assign S_AXI_FMAP_RD_rlast[0] = S_AXI_FMAP_RD_1_RLAST;
  assign S_AXI_FMAP_RD_rresp[1:0] = S_AXI_FMAP_RD_1_RRESP;
  assign S_AXI_FMAP_RD_rvalid[0] = S_AXI_FMAP_RD_1_RVALID;
  assign S_AXI_FMAP_RD_wready[0] = S_AXI_FMAP_RD_1_WREADY;
  assign S_AXI_FMAP_WR_1_ARADDR = S_AXI_FMAP_WR_araddr[63:0];
  assign S_AXI_FMAP_WR_1_ARBURST = S_AXI_FMAP_WR_arburst[1:0];
  assign S_AXI_FMAP_WR_1_ARCACHE = S_AXI_FMAP_WR_arcache[3:0];
  assign S_AXI_FMAP_WR_1_ARID = S_AXI_FMAP_WR_arid[15:0];
  assign S_AXI_FMAP_WR_1_ARLEN = S_AXI_FMAP_WR_arlen[7:0];
  assign S_AXI_FMAP_WR_1_ARLOCK = S_AXI_FMAP_WR_arlock[0];
  assign S_AXI_FMAP_WR_1_ARPROT = S_AXI_FMAP_WR_arprot[2:0];
  assign S_AXI_FMAP_WR_1_ARQOS = S_AXI_FMAP_WR_arqos[3:0];
  assign S_AXI_FMAP_WR_1_ARREGION = S_AXI_FMAP_WR_arregion[3:0];
  assign S_AXI_FMAP_WR_1_ARSIZE = S_AXI_FMAP_WR_arsize[2:0];
  assign S_AXI_FMAP_WR_1_ARVALID = S_AXI_FMAP_WR_arvalid[0];
  assign S_AXI_FMAP_WR_1_AWADDR = S_AXI_FMAP_WR_awaddr[63:0];
  assign S_AXI_FMAP_WR_1_AWBURST = S_AXI_FMAP_WR_awburst[1:0];
  assign S_AXI_FMAP_WR_1_AWCACHE = S_AXI_FMAP_WR_awcache[3:0];
  assign S_AXI_FMAP_WR_1_AWID = S_AXI_FMAP_WR_awid[15:0];
  assign S_AXI_FMAP_WR_1_AWLEN = S_AXI_FMAP_WR_awlen[7:0];
  assign S_AXI_FMAP_WR_1_AWLOCK = S_AXI_FMAP_WR_awlock[0];
  assign S_AXI_FMAP_WR_1_AWPROT = S_AXI_FMAP_WR_awprot[2:0];
  assign S_AXI_FMAP_WR_1_AWQOS = S_AXI_FMAP_WR_awqos[3:0];
  assign S_AXI_FMAP_WR_1_AWREGION = S_AXI_FMAP_WR_awregion[3:0];
  assign S_AXI_FMAP_WR_1_AWSIZE = S_AXI_FMAP_WR_awsize[2:0];
  assign S_AXI_FMAP_WR_1_AWVALID = S_AXI_FMAP_WR_awvalid[0];
  assign S_AXI_FMAP_WR_1_BREADY = S_AXI_FMAP_WR_bready[0];
  assign S_AXI_FMAP_WR_1_RREADY = S_AXI_FMAP_WR_rready[0];
  assign S_AXI_FMAP_WR_1_WDATA = S_AXI_FMAP_WR_wdata[511:0];
  assign S_AXI_FMAP_WR_1_WLAST = S_AXI_FMAP_WR_wlast[0];
  assign S_AXI_FMAP_WR_1_WSTRB = S_AXI_FMAP_WR_wstrb[63:0];
  assign S_AXI_FMAP_WR_1_WVALID = S_AXI_FMAP_WR_wvalid[0];
  assign S_AXI_FMAP_WR_arready[0] = S_AXI_FMAP_WR_1_ARREADY;
  assign S_AXI_FMAP_WR_awready[0] = S_AXI_FMAP_WR_1_AWREADY;
  assign S_AXI_FMAP_WR_bid[15:0] = S_AXI_FMAP_WR_1_BID;
  assign S_AXI_FMAP_WR_bresp[1:0] = S_AXI_FMAP_WR_1_BRESP;
  assign S_AXI_FMAP_WR_bvalid[0] = S_AXI_FMAP_WR_1_BVALID;
  assign S_AXI_FMAP_WR_rdata[511:0] = S_AXI_FMAP_WR_1_RDATA;
  assign S_AXI_FMAP_WR_rid[15:0] = S_AXI_FMAP_WR_1_RID;
  assign S_AXI_FMAP_WR_rlast[0] = S_AXI_FMAP_WR_1_RLAST;
  assign S_AXI_FMAP_WR_rresp[1:0] = S_AXI_FMAP_WR_1_RRESP;
  assign S_AXI_FMAP_WR_rvalid[0] = S_AXI_FMAP_WR_1_RVALID;
  assign S_AXI_FMAP_WR_wready[0] = S_AXI_FMAP_WR_1_WREADY;
  assign S_AXI_WGT_1_ARADDR = S_AXI_WGT_araddr[63:0];
  assign S_AXI_WGT_1_ARBURST = S_AXI_WGT_arburst[1:0];
  assign S_AXI_WGT_1_ARCACHE = S_AXI_WGT_arcache[3:0];
  assign S_AXI_WGT_1_ARID = S_AXI_WGT_arid[15:0];
  assign S_AXI_WGT_1_ARLEN = S_AXI_WGT_arlen[7:0];
  assign S_AXI_WGT_1_ARLOCK = S_AXI_WGT_arlock[0];
  assign S_AXI_WGT_1_ARPROT = S_AXI_WGT_arprot[2:0];
  assign S_AXI_WGT_1_ARQOS = S_AXI_WGT_arqos[3:0];
  assign S_AXI_WGT_1_ARREGION = S_AXI_WGT_arregion[3:0];
  assign S_AXI_WGT_1_ARSIZE = S_AXI_WGT_arsize[2:0];
  assign S_AXI_WGT_1_ARVALID = S_AXI_WGT_arvalid[0];
  assign S_AXI_WGT_1_AWADDR = S_AXI_WGT_awaddr[63:0];
  assign S_AXI_WGT_1_AWBURST = S_AXI_WGT_awburst[1:0];
  assign S_AXI_WGT_1_AWCACHE = S_AXI_WGT_awcache[3:0];
  assign S_AXI_WGT_1_AWID = S_AXI_WGT_awid[15:0];
  assign S_AXI_WGT_1_AWLEN = S_AXI_WGT_awlen[7:0];
  assign S_AXI_WGT_1_AWLOCK = S_AXI_WGT_awlock[0];
  assign S_AXI_WGT_1_AWPROT = S_AXI_WGT_awprot[2:0];
  assign S_AXI_WGT_1_AWQOS = S_AXI_WGT_awqos[3:0];
  assign S_AXI_WGT_1_AWREGION = S_AXI_WGT_awregion[3:0];
  assign S_AXI_WGT_1_AWSIZE = S_AXI_WGT_awsize[2:0];
  assign S_AXI_WGT_1_AWVALID = S_AXI_WGT_awvalid[0];
  assign S_AXI_WGT_1_BREADY = S_AXI_WGT_bready[0];
  assign S_AXI_WGT_1_RREADY = S_AXI_WGT_rready[0];
  assign S_AXI_WGT_1_WDATA = S_AXI_WGT_wdata[511:0];
  assign S_AXI_WGT_1_WLAST = S_AXI_WGT_wlast[0];
  assign S_AXI_WGT_1_WSTRB = S_AXI_WGT_wstrb[63:0];
  assign S_AXI_WGT_1_WVALID = S_AXI_WGT_wvalid[0];
  assign S_AXI_WGT_arready[0] = S_AXI_WGT_1_ARREADY;
  assign S_AXI_WGT_awready[0] = S_AXI_WGT_1_AWREADY;
  assign S_AXI_WGT_bid[15:0] = S_AXI_WGT_1_BID;
  assign S_AXI_WGT_bresp[1:0] = S_AXI_WGT_1_BRESP;
  assign S_AXI_WGT_bvalid[0] = S_AXI_WGT_1_BVALID;
  assign S_AXI_WGT_rdata[511:0] = S_AXI_WGT_1_RDATA;
  assign S_AXI_WGT_rid[15:0] = S_AXI_WGT_1_RID;
  assign S_AXI_WGT_rlast[0] = S_AXI_WGT_1_RLAST;
  assign S_AXI_WGT_rresp[1:0] = S_AXI_WGT_1_RRESP;
  assign S_AXI_WGT_rvalid[0] = S_AXI_WGT_1_RVALID;
  assign S_AXI_WGT_wready[0] = S_AXI_WGT_1_WREADY;
  assign ddr4_dimm1_act_n[0] = axi_noc_0_CH0_DDR4_0_ACT_N;
  assign ddr4_dimm1_adr[16:0] = axi_noc_0_CH0_DDR4_0_ADR;
  assign ddr4_dimm1_ba[1:0] = axi_noc_0_CH0_DDR4_0_BA;
  assign ddr4_dimm1_bg[1:0] = axi_noc_0_CH0_DDR4_0_BG;
  assign ddr4_dimm1_ck_c[0] = axi_noc_0_CH0_DDR4_0_CK_C;
  assign ddr4_dimm1_ck_t[0] = axi_noc_0_CH0_DDR4_0_CK_T;
  assign ddr4_dimm1_cke[0] = axi_noc_0_CH0_DDR4_0_CKE;
  assign ddr4_dimm1_cs_n[0] = axi_noc_0_CH0_DDR4_0_CS_N;
  assign ddr4_dimm1_odt[0] = axi_noc_0_CH0_DDR4_0_ODT;
  assign ddr4_dimm1_reset_n[0] = axi_noc_0_CH0_DDR4_0_RESET_N;
  assign pl_clk0_1 = pl_clk0;
  vck190_noc_ddr_bd_axi_noc_0_1 axi_noc_0
       (.CH0_DDR4_0_act_n(axi_noc_0_CH0_DDR4_0_ACT_N),
        .CH0_DDR4_0_adr(axi_noc_0_CH0_DDR4_0_ADR),
        .CH0_DDR4_0_ba(axi_noc_0_CH0_DDR4_0_BA),
        .CH0_DDR4_0_bg(axi_noc_0_CH0_DDR4_0_BG),
        .CH0_DDR4_0_ck_c(axi_noc_0_CH0_DDR4_0_CK_C),
        .CH0_DDR4_0_ck_t(axi_noc_0_CH0_DDR4_0_CK_T),
        .CH0_DDR4_0_cke(axi_noc_0_CH0_DDR4_0_CKE),
        .CH0_DDR4_0_cs_n(axi_noc_0_CH0_DDR4_0_CS_N),
        .CH0_DDR4_0_dm_n(ddr4_dimm1_dm_n[7:0]),
        .CH0_DDR4_0_dq(ddr4_dimm1_dq[63:0]),
        .CH0_DDR4_0_dqs_c(ddr4_dimm1_dqs_c[7:0]),
        .CH0_DDR4_0_dqs_t(ddr4_dimm1_dqs_t[7:0]),
        .CH0_DDR4_0_odt(axi_noc_0_CH0_DDR4_0_ODT),
        .CH0_DDR4_0_reset_n(axi_noc_0_CH0_DDR4_0_RESET_N),
        .S00_AXI_araddr(S_AXI_WGT_1_ARADDR),
        .S00_AXI_arburst(S_AXI_WGT_1_ARBURST),
        .S00_AXI_arcache(S_AXI_WGT_1_ARCACHE),
        .S00_AXI_arid(S_AXI_WGT_1_ARID),
        .S00_AXI_arlen(S_AXI_WGT_1_ARLEN),
        .S00_AXI_arlock(S_AXI_WGT_1_ARLOCK),
        .S00_AXI_arprot(S_AXI_WGT_1_ARPROT),
        .S00_AXI_arqos(S_AXI_WGT_1_ARQOS),
        .S00_AXI_arready(S_AXI_WGT_1_ARREADY),
        .S00_AXI_arregion(S_AXI_WGT_1_ARREGION),
        .S00_AXI_arsize(S_AXI_WGT_1_ARSIZE),
        .S00_AXI_arvalid(S_AXI_WGT_1_ARVALID),
        .S00_AXI_awaddr(S_AXI_WGT_1_AWADDR),
        .S00_AXI_awburst(S_AXI_WGT_1_AWBURST),
        .S00_AXI_awcache(S_AXI_WGT_1_AWCACHE),
        .S00_AXI_awid(S_AXI_WGT_1_AWID),
        .S00_AXI_awlen(S_AXI_WGT_1_AWLEN),
        .S00_AXI_awlock(S_AXI_WGT_1_AWLOCK),
        .S00_AXI_awprot(S_AXI_WGT_1_AWPROT),
        .S00_AXI_awqos(S_AXI_WGT_1_AWQOS),
        .S00_AXI_awready(S_AXI_WGT_1_AWREADY),
        .S00_AXI_awregion(S_AXI_WGT_1_AWREGION),
        .S00_AXI_awsize(S_AXI_WGT_1_AWSIZE),
        .S00_AXI_awvalid(S_AXI_WGT_1_AWVALID),
        .S00_AXI_bid(S_AXI_WGT_1_BID),
        .S00_AXI_bready(S_AXI_WGT_1_BREADY),
        .S00_AXI_bresp(S_AXI_WGT_1_BRESP),
        .S00_AXI_bvalid(S_AXI_WGT_1_BVALID),
        .S00_AXI_rdata(S_AXI_WGT_1_RDATA),
        .S00_AXI_rid(S_AXI_WGT_1_RID),
        .S00_AXI_rlast(S_AXI_WGT_1_RLAST),
        .S00_AXI_rready(S_AXI_WGT_1_RREADY),
        .S00_AXI_rresp(S_AXI_WGT_1_RRESP),
        .S00_AXI_rvalid(S_AXI_WGT_1_RVALID),
        .S00_AXI_wdata(S_AXI_WGT_1_WDATA),
        .S00_AXI_wlast(S_AXI_WGT_1_WLAST),
        .S00_AXI_wready(S_AXI_WGT_1_WREADY),
        .S00_AXI_wstrb(S_AXI_WGT_1_WSTRB),
        .S00_AXI_wvalid(S_AXI_WGT_1_WVALID),
        .S01_AXI_araddr(S_AXI_FMAP_RD_1_ARADDR),
        .S01_AXI_arburst(S_AXI_FMAP_RD_1_ARBURST),
        .S01_AXI_arcache(S_AXI_FMAP_RD_1_ARCACHE),
        .S01_AXI_arid(S_AXI_FMAP_RD_1_ARID),
        .S01_AXI_arlen(S_AXI_FMAP_RD_1_ARLEN),
        .S01_AXI_arlock(S_AXI_FMAP_RD_1_ARLOCK),
        .S01_AXI_arprot(S_AXI_FMAP_RD_1_ARPROT),
        .S01_AXI_arqos(S_AXI_FMAP_RD_1_ARQOS),
        .S01_AXI_arready(S_AXI_FMAP_RD_1_ARREADY),
        .S01_AXI_arregion(S_AXI_FMAP_RD_1_ARREGION),
        .S01_AXI_arsize(S_AXI_FMAP_RD_1_ARSIZE),
        .S01_AXI_arvalid(S_AXI_FMAP_RD_1_ARVALID),
        .S01_AXI_awaddr(S_AXI_FMAP_RD_1_AWADDR),
        .S01_AXI_awburst(S_AXI_FMAP_RD_1_AWBURST),
        .S01_AXI_awcache(S_AXI_FMAP_RD_1_AWCACHE),
        .S01_AXI_awid(S_AXI_FMAP_RD_1_AWID),
        .S01_AXI_awlen(S_AXI_FMAP_RD_1_AWLEN),
        .S01_AXI_awlock(S_AXI_FMAP_RD_1_AWLOCK),
        .S01_AXI_awprot(S_AXI_FMAP_RD_1_AWPROT),
        .S01_AXI_awqos(S_AXI_FMAP_RD_1_AWQOS),
        .S01_AXI_awready(S_AXI_FMAP_RD_1_AWREADY),
        .S01_AXI_awregion(S_AXI_FMAP_RD_1_AWREGION),
        .S01_AXI_awsize(S_AXI_FMAP_RD_1_AWSIZE),
        .S01_AXI_awvalid(S_AXI_FMAP_RD_1_AWVALID),
        .S01_AXI_bid(S_AXI_FMAP_RD_1_BID),
        .S01_AXI_bready(S_AXI_FMAP_RD_1_BREADY),
        .S01_AXI_bresp(S_AXI_FMAP_RD_1_BRESP),
        .S01_AXI_bvalid(S_AXI_FMAP_RD_1_BVALID),
        .S01_AXI_rdata(S_AXI_FMAP_RD_1_RDATA),
        .S01_AXI_rid(S_AXI_FMAP_RD_1_RID),
        .S01_AXI_rlast(S_AXI_FMAP_RD_1_RLAST),
        .S01_AXI_rready(S_AXI_FMAP_RD_1_RREADY),
        .S01_AXI_rresp(S_AXI_FMAP_RD_1_RRESP),
        .S01_AXI_rvalid(S_AXI_FMAP_RD_1_RVALID),
        .S01_AXI_wdata(S_AXI_FMAP_RD_1_WDATA),
        .S01_AXI_wlast(S_AXI_FMAP_RD_1_WLAST),
        .S01_AXI_wready(S_AXI_FMAP_RD_1_WREADY),
        .S01_AXI_wstrb(S_AXI_FMAP_RD_1_WSTRB),
        .S01_AXI_wvalid(S_AXI_FMAP_RD_1_WVALID),
        .S02_AXI_araddr(S_AXI_FMAP_WR_1_ARADDR),
        .S02_AXI_arburst(S_AXI_FMAP_WR_1_ARBURST),
        .S02_AXI_arcache(S_AXI_FMAP_WR_1_ARCACHE),
        .S02_AXI_arid(S_AXI_FMAP_WR_1_ARID),
        .S02_AXI_arlen(S_AXI_FMAP_WR_1_ARLEN),
        .S02_AXI_arlock(S_AXI_FMAP_WR_1_ARLOCK),
        .S02_AXI_arprot(S_AXI_FMAP_WR_1_ARPROT),
        .S02_AXI_arqos(S_AXI_FMAP_WR_1_ARQOS),
        .S02_AXI_arready(S_AXI_FMAP_WR_1_ARREADY),
        .S02_AXI_arregion(S_AXI_FMAP_WR_1_ARREGION),
        .S02_AXI_arsize(S_AXI_FMAP_WR_1_ARSIZE),
        .S02_AXI_arvalid(S_AXI_FMAP_WR_1_ARVALID),
        .S02_AXI_awaddr(S_AXI_FMAP_WR_1_AWADDR),
        .S02_AXI_awburst(S_AXI_FMAP_WR_1_AWBURST),
        .S02_AXI_awcache(S_AXI_FMAP_WR_1_AWCACHE),
        .S02_AXI_awid(S_AXI_FMAP_WR_1_AWID),
        .S02_AXI_awlen(S_AXI_FMAP_WR_1_AWLEN),
        .S02_AXI_awlock(S_AXI_FMAP_WR_1_AWLOCK),
        .S02_AXI_awprot(S_AXI_FMAP_WR_1_AWPROT),
        .S02_AXI_awqos(S_AXI_FMAP_WR_1_AWQOS),
        .S02_AXI_awready(S_AXI_FMAP_WR_1_AWREADY),
        .S02_AXI_awregion(S_AXI_FMAP_WR_1_AWREGION),
        .S02_AXI_awsize(S_AXI_FMAP_WR_1_AWSIZE),
        .S02_AXI_awvalid(S_AXI_FMAP_WR_1_AWVALID),
        .S02_AXI_bid(S_AXI_FMAP_WR_1_BID),
        .S02_AXI_bready(S_AXI_FMAP_WR_1_BREADY),
        .S02_AXI_bresp(S_AXI_FMAP_WR_1_BRESP),
        .S02_AXI_bvalid(S_AXI_FMAP_WR_1_BVALID),
        .S02_AXI_rdata(S_AXI_FMAP_WR_1_RDATA),
        .S02_AXI_rid(S_AXI_FMAP_WR_1_RID),
        .S02_AXI_rlast(S_AXI_FMAP_WR_1_RLAST),
        .S02_AXI_rready(S_AXI_FMAP_WR_1_RREADY),
        .S02_AXI_rresp(S_AXI_FMAP_WR_1_RRESP),
        .S02_AXI_rvalid(S_AXI_FMAP_WR_1_RVALID),
        .S02_AXI_wdata(S_AXI_FMAP_WR_1_WDATA),
        .S02_AXI_wlast(S_AXI_FMAP_WR_1_WLAST),
        .S02_AXI_wready(S_AXI_FMAP_WR_1_WREADY),
        .S02_AXI_wstrb(S_AXI_FMAP_WR_1_WSTRB),
        .S02_AXI_wvalid(S_AXI_FMAP_WR_1_WVALID),
        .aclk0(pl_clk0_1),
        .sys_clk0(pl_clk0_1));
endmodule
