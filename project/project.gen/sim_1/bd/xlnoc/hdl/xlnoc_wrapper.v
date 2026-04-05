//Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
//--------------------------------------------------------------------------------
//Tool Version: Vivado v.2022.2 (win64) Build 3671981 Fri Oct 14 05:00:03 MDT 2022
//Date        : Thu Apr  2 14:54:05 2026
//Host        : DESKTOP-ISTDRED running 64-bit major release  (build 9200)
//Command     : generate_target xlnoc_wrapper.bd
//Design      : xlnoc_wrapper
//Purpose     : IP block netlist
//--------------------------------------------------------------------------------
`timescale 1 ps / 1 ps

module xlnoc_wrapper
   (nps_0_MNPP_N_credit_rdy,
    nps_0_MNPP_N_credit_return,
    nps_0_MNPP_N_flit,
    nps_0_MNPP_N_valid,
    nps_0_SNPP_N_credit_rdy,
    nps_0_SNPP_N_credit_return,
    nps_0_SNPP_N_flit,
    nps_0_SNPP_N_valid,
    nps_1_MNPP_S_credit_rdy,
    nps_1_MNPP_S_credit_return,
    nps_1_MNPP_S_flit,
    nps_1_MNPP_S_valid,
    nps_1_SNPP_S_credit_rdy,
    nps_1_SNPP_S_credit_return,
    nps_1_SNPP_S_flit,
    nps_1_SNPP_S_valid,
    nps_3_MNPP_S_credit_rdy,
    nps_3_MNPP_S_credit_return,
    nps_3_MNPP_S_flit,
    nps_3_MNPP_S_valid,
    nps_3_SNPP_S_credit_rdy,
    nps_3_SNPP_S_credit_return,
    nps_3_SNPP_S_flit,
    nps_3_SNPP_S_valid,
    nps_7_MNPP_S_credit_rdy,
    nps_7_MNPP_S_credit_return,
    nps_7_MNPP_S_flit,
    nps_7_MNPP_S_valid,
    nps_7_SNPP_S_credit_rdy,
    nps_7_SNPP_S_credit_return,
    nps_7_SNPP_S_flit,
    nps_7_SNPP_S_valid);
  output [0:0]nps_0_MNPP_N_credit_rdy;
  input [7:0]nps_0_MNPP_N_credit_return;
  output [181:0]nps_0_MNPP_N_flit;
  output [7:0]nps_0_MNPP_N_valid;
  input [0:0]nps_0_SNPP_N_credit_rdy;
  output [7:0]nps_0_SNPP_N_credit_return;
  input [181:0]nps_0_SNPP_N_flit;
  input [7:0]nps_0_SNPP_N_valid;
  output [0:0]nps_1_MNPP_S_credit_rdy;
  input [7:0]nps_1_MNPP_S_credit_return;
  output [181:0]nps_1_MNPP_S_flit;
  output [7:0]nps_1_MNPP_S_valid;
  input [0:0]nps_1_SNPP_S_credit_rdy;
  output [7:0]nps_1_SNPP_S_credit_return;
  input [181:0]nps_1_SNPP_S_flit;
  input [7:0]nps_1_SNPP_S_valid;
  output [0:0]nps_3_MNPP_S_credit_rdy;
  input [7:0]nps_3_MNPP_S_credit_return;
  output [181:0]nps_3_MNPP_S_flit;
  output [7:0]nps_3_MNPP_S_valid;
  input [0:0]nps_3_SNPP_S_credit_rdy;
  output [7:0]nps_3_SNPP_S_credit_return;
  input [181:0]nps_3_SNPP_S_flit;
  input [7:0]nps_3_SNPP_S_valid;
  output [0:0]nps_7_MNPP_S_credit_rdy;
  input [7:0]nps_7_MNPP_S_credit_return;
  output [181:0]nps_7_MNPP_S_flit;
  output [7:0]nps_7_MNPP_S_valid;
  input [0:0]nps_7_SNPP_S_credit_rdy;
  output [7:0]nps_7_SNPP_S_credit_return;
  input [181:0]nps_7_SNPP_S_flit;
  input [7:0]nps_7_SNPP_S_valid;

  wire [0:0]nps_0_MNPP_N_credit_rdy;
  wire [7:0]nps_0_MNPP_N_credit_return;
  wire [181:0]nps_0_MNPP_N_flit;
  wire [7:0]nps_0_MNPP_N_valid;
  wire [0:0]nps_0_SNPP_N_credit_rdy;
  wire [7:0]nps_0_SNPP_N_credit_return;
  wire [181:0]nps_0_SNPP_N_flit;
  wire [7:0]nps_0_SNPP_N_valid;
  wire [0:0]nps_1_MNPP_S_credit_rdy;
  wire [7:0]nps_1_MNPP_S_credit_return;
  wire [181:0]nps_1_MNPP_S_flit;
  wire [7:0]nps_1_MNPP_S_valid;
  wire [0:0]nps_1_SNPP_S_credit_rdy;
  wire [7:0]nps_1_SNPP_S_credit_return;
  wire [181:0]nps_1_SNPP_S_flit;
  wire [7:0]nps_1_SNPP_S_valid;
  wire [0:0]nps_3_MNPP_S_credit_rdy;
  wire [7:0]nps_3_MNPP_S_credit_return;
  wire [181:0]nps_3_MNPP_S_flit;
  wire [7:0]nps_3_MNPP_S_valid;
  wire [0:0]nps_3_SNPP_S_credit_rdy;
  wire [7:0]nps_3_SNPP_S_credit_return;
  wire [181:0]nps_3_SNPP_S_flit;
  wire [7:0]nps_3_SNPP_S_valid;
  wire [0:0]nps_7_MNPP_S_credit_rdy;
  wire [7:0]nps_7_MNPP_S_credit_return;
  wire [181:0]nps_7_MNPP_S_flit;
  wire [7:0]nps_7_MNPP_S_valid;
  wire [0:0]nps_7_SNPP_S_credit_rdy;
  wire [7:0]nps_7_SNPP_S_credit_return;
  wire [181:0]nps_7_SNPP_S_flit;
  wire [7:0]nps_7_SNPP_S_valid;

  xlnoc xlnoc_i
       (.nps_0_MNPP_N_credit_rdy(nps_0_MNPP_N_credit_rdy),
        .nps_0_MNPP_N_credit_return(nps_0_MNPP_N_credit_return),
        .nps_0_MNPP_N_flit(nps_0_MNPP_N_flit),
        .nps_0_MNPP_N_valid(nps_0_MNPP_N_valid),
        .nps_0_SNPP_N_credit_rdy(nps_0_SNPP_N_credit_rdy),
        .nps_0_SNPP_N_credit_return(nps_0_SNPP_N_credit_return),
        .nps_0_SNPP_N_flit(nps_0_SNPP_N_flit),
        .nps_0_SNPP_N_valid(nps_0_SNPP_N_valid),
        .nps_1_MNPP_S_credit_rdy(nps_1_MNPP_S_credit_rdy),
        .nps_1_MNPP_S_credit_return(nps_1_MNPP_S_credit_return),
        .nps_1_MNPP_S_flit(nps_1_MNPP_S_flit),
        .nps_1_MNPP_S_valid(nps_1_MNPP_S_valid),
        .nps_1_SNPP_S_credit_rdy(nps_1_SNPP_S_credit_rdy),
        .nps_1_SNPP_S_credit_return(nps_1_SNPP_S_credit_return),
        .nps_1_SNPP_S_flit(nps_1_SNPP_S_flit),
        .nps_1_SNPP_S_valid(nps_1_SNPP_S_valid),
        .nps_3_MNPP_S_credit_rdy(nps_3_MNPP_S_credit_rdy),
        .nps_3_MNPP_S_credit_return(nps_3_MNPP_S_credit_return),
        .nps_3_MNPP_S_flit(nps_3_MNPP_S_flit),
        .nps_3_MNPP_S_valid(nps_3_MNPP_S_valid),
        .nps_3_SNPP_S_credit_rdy(nps_3_SNPP_S_credit_rdy),
        .nps_3_SNPP_S_credit_return(nps_3_SNPP_S_credit_return),
        .nps_3_SNPP_S_flit(nps_3_SNPP_S_flit),
        .nps_3_SNPP_S_valid(nps_3_SNPP_S_valid),
        .nps_7_MNPP_S_credit_rdy(nps_7_MNPP_S_credit_rdy),
        .nps_7_MNPP_S_credit_return(nps_7_MNPP_S_credit_return),
        .nps_7_MNPP_S_flit(nps_7_MNPP_S_flit),
        .nps_7_MNPP_S_valid(nps_7_MNPP_S_valid),
        .nps_7_SNPP_S_credit_rdy(nps_7_SNPP_S_credit_rdy),
        .nps_7_SNPP_S_credit_return(nps_7_SNPP_S_credit_return),
        .nps_7_SNPP_S_flit(nps_7_SNPP_S_flit),
        .nps_7_SNPP_S_valid(nps_7_SNPP_S_valid));
endmodule
