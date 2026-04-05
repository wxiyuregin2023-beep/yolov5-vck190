// (c) Copyright 1995-2026 Xilinx, Inc. All rights reserved.
// 
// This file contains confidential and proprietary information
// of Xilinx, Inc. and is protected under U.S. and
// international copyright and other intellectual property
// laws.
// 
// DISCLAIMER
// This disclaimer is not a license and does not grant any
// rights to the materials distributed herewith. Except as
// otherwise provided in a valid license issued to you by
// Xilinx, and to the maximum extent permitted by applicable
// law: (1) THESE MATERIALS ARE MADE AVAILABLE "AS IS" AND
// WITH ALL FAULTS, AND XILINX HEREBY DISCLAIMS ALL WARRANTIES
// AND CONDITIONS, EXPRESS, IMPLIED, OR STATUTORY, INCLUDING
// BUT NOT LIMITED TO WARRANTIES OF MERCHANTABILITY, NON-
// INFRINGEMENT, OR FITNESS FOR ANY PARTICULAR PURPOSE; and
// (2) Xilinx shall not be liable (whether in contract or tort,
// including negligence, or under any other theory of
// liability) for any loss or damage of any kind or nature
// related to, arising under or in connection with these
// materials, including for any direct, or any indirect,
// special, incidental, or consequential loss or damage
// (including loss of data, profits, goodwill, or any type of
// loss or damage suffered as a result of any action brought
// by a third party) even if such damage or loss was
// reasonably foreseeable or Xilinx had been advised of the
// possibility of the same.
// 
// CRITICAL APPLICATIONS
// Xilinx products are not designed or intended to be fail-
// safe, or for use in any application requiring fail-safe
// performance, such as life-support or safety devices or
// systems, Class III medical devices, nuclear facilities,
// applications related to the deployment of airbags, or any
// other applications that could lead to death, personal
// injury, or severe property or environmental damage
// (individually and collectively, "Critical
// Applications"). Customer assumes the sole risk and
// liability of any use of Xilinx products in Critical
// Applications, subject only to applicable laws and
// regulations governing limitations on product liability.
// 
// THIS COPYRIGHT NOTICE AND DISCLAIMER MUST BE RETAINED AS
// PART OF THIS FILE AT ALL TIMES.
// 
// DO NOT MODIFY THIS FILE.

// IP VLNV: xilinx.com:ip:ddr_responder:1.0
// IP Revision: 5

// The following must be inserted into your Verilog file for this
// core to be instantiated. Change the instance name and port connections
// (in parentheses) to your own signal names.

//----------- Begin Cut here for INSTANTIATION Template ---// INST_TAG
ddr_responder_0 your_instance_name (
  .ddr4_adr(ddr4_adr),                    // input wire [16 : 0] ddr4_adr
  .ddr4_ba(ddr4_ba),                      // input wire [1 : 0] ddr4_ba
  .ddr4_bg(ddr4_bg),                      // input wire [1 : 0] ddr4_bg
  .ddr4_cke(ddr4_cke),                    // input wire [0 : 0] ddr4_cke
  .ddr4_ck_t(ddr4_ck_t),                  // input wire [0 : 0] ddr4_ck_t
  .ddr4_ck_c(ddr4_ck_c),                  // input wire [0 : 0] ddr4_ck_c
  .ddr4_cs_n(ddr4_cs_n),                  // input wire [0 : 0] ddr4_cs_n
  .ddr4_dm_dbi_n(ddr4_dm_dbi_n),          // inout wire [7 : 0] ddr4_dm_dbi_n
  .ddr4_dq(ddr4_dq),                      // inout wire [63 : 0] ddr4_dq
  .ddr4_dqs_c(ddr4_dqs_c),                // inout wire [7 : 0] ddr4_dqs_c
  .ddr4_dqs_t(ddr4_dqs_t),                // inout wire [7 : 0] ddr4_dqs_t
  .ddr4_odt(ddr4_odt),                    // input wire [0 : 0] ddr4_odt
  .ddr4_parity(ddr4_parity),              // input wire ddr4_parity
  .ddr4_reset_n(ddr4_reset_n),            // input wire ddr4_reset_n
  .ddr4_alert_n(ddr4_alert_n),            // output wire ddr4_alert_n
  .ddr4_act_n(ddr4_act_n),                // input wire ddr4_act_n
  .ddr4_out_adr(ddr4_out_adr),            // output wire [16 : 0] ddr4_out_adr
  .ddr4_out_ba(ddr4_out_ba),              // output wire [1 : 0] ddr4_out_ba
  .ddr4_out_bg(ddr4_out_bg),              // output wire [1 : 0] ddr4_out_bg
  .ddr4_out_cke(ddr4_out_cke),            // output wire [0 : 0] ddr4_out_cke
  .ddr4_out_ck_t(ddr4_out_ck_t),          // output wire [0 : 0] ddr4_out_ck_t
  .ddr4_out_ck_c(ddr4_out_ck_c),          // output wire [0 : 0] ddr4_out_ck_c
  .ddr4_out_cs_n(ddr4_out_cs_n),          // output wire [0 : 0] ddr4_out_cs_n
  .ddr4_out_dm_dbi_n(ddr4_out_dm_dbi_n),  // inout wire [7 : 0] ddr4_out_dm_dbi_n
  .ddr4_out_dq(ddr4_out_dq),              // inout wire [63 : 0] ddr4_out_dq
  .ddr4_out_dqs_c(ddr4_out_dqs_c),        // inout wire [7 : 0] ddr4_out_dqs_c
  .ddr4_out_dqs_t(ddr4_out_dqs_t),        // inout wire [7 : 0] ddr4_out_dqs_t
  .ddr4_out_odt(ddr4_out_odt),            // output wire [0 : 0] ddr4_out_odt
  .ddr4_out_parity(ddr4_out_parity),      // output wire ddr4_out_parity
  .ddr4_out_reset_n(ddr4_out_reset_n),    // output wire ddr4_out_reset_n
  .ddr4_out_alert_n(ddr4_out_alert_n),    // input wire ddr4_out_alert_n
  .ddr4_out_act_n(ddr4_out_act_n)        // output wire ddr4_out_act_n
);
// INST_TAG_END ------ End INSTANTIATION Template ---------

// You must compile the wrapper file ddr_responder_0.v when simulating
// the core, ddr_responder_0. When compiling the wrapper file, be sure to
// reference the Verilog simulation library.

