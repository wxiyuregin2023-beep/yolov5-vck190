-- (c) Copyright 1995-2026 Xilinx, Inc. All rights reserved.
-- 
-- This file contains confidential and proprietary information
-- of Xilinx, Inc. and is protected under U.S. and
-- international copyright and other intellectual property
-- laws.
-- 
-- DISCLAIMER
-- This disclaimer is not a license and does not grant any
-- rights to the materials distributed herewith. Except as
-- otherwise provided in a valid license issued to you by
-- Xilinx, and to the maximum extent permitted by applicable
-- law: (1) THESE MATERIALS ARE MADE AVAILABLE "AS IS" AND
-- WITH ALL FAULTS, AND XILINX HEREBY DISCLAIMS ALL WARRANTIES
-- AND CONDITIONS, EXPRESS, IMPLIED, OR STATUTORY, INCLUDING
-- BUT NOT LIMITED TO WARRANTIES OF MERCHANTABILITY, NON-
-- INFRINGEMENT, OR FITNESS FOR ANY PARTICULAR PURPOSE; and
-- (2) Xilinx shall not be liable (whether in contract or tort,
-- including negligence, or under any other theory of
-- liability) for any loss or damage of any kind or nature
-- related to, arising under or in connection with these
-- materials, including for any direct, or any indirect,
-- special, incidental, or consequential loss or damage
-- (including loss of data, profits, goodwill, or any type of
-- loss or damage suffered as a result of any action brought
-- by a third party) even if such damage or loss was
-- reasonably foreseeable or Xilinx had been advised of the
-- possibility of the same.
-- 
-- CRITICAL APPLICATIONS
-- Xilinx products are not designed or intended to be fail-
-- safe, or for use in any application requiring fail-safe
-- performance, such as life-support or safety devices or
-- systems, Class III medical devices, nuclear facilities,
-- applications related to the deployment of airbags, or any
-- other applications that could lead to death, personal
-- injury, or severe property or environmental damage
-- (individually and collectively, "Critical
-- Applications"). Customer assumes the sole risk and
-- liability of any use of Xilinx products in Critical
-- Applications, subject only to applicable laws and
-- regulations governing limitations on product liability.
-- 
-- THIS COPYRIGHT NOTICE AND DISCLAIMER MUST BE RETAINED AS
-- PART OF THIS FILE AT ALL TIMES.
-- 
-- DO NOT MODIFY THIS FILE.
-- IP VLNV: xilinx.com:ip:ddr_responder:1.0
-- IP Revision: 5

-- The following code must appear in the VHDL architecture header.

------------- Begin Cut here for COMPONENT Declaration ------ COMP_TAG
COMPONENT ddr_responder_0
  PORT (
    ddr4_adr : IN STD_LOGIC_VECTOR(16 DOWNTO 0);
    ddr4_ba : IN STD_LOGIC_VECTOR(1 DOWNTO 0);
    ddr4_bg : IN STD_LOGIC_VECTOR(1 DOWNTO 0);
    ddr4_cke : IN STD_LOGIC_VECTOR(0 DOWNTO 0);
    ddr4_ck_t : IN STD_LOGIC_VECTOR(0 DOWNTO 0);
    ddr4_ck_c : IN STD_LOGIC_VECTOR(0 DOWNTO 0);
    ddr4_cs_n : IN STD_LOGIC_VECTOR(0 DOWNTO 0);
    ddr4_dm_dbi_n : INOUT STD_LOGIC_VECTOR(7 DOWNTO 0);
    ddr4_dq : INOUT STD_LOGIC_VECTOR(63 DOWNTO 0);
    ddr4_dqs_c : INOUT STD_LOGIC_VECTOR(7 DOWNTO 0);
    ddr4_dqs_t : INOUT STD_LOGIC_VECTOR(7 DOWNTO 0);
    ddr4_odt : IN STD_LOGIC_VECTOR(0 DOWNTO 0);
    ddr4_parity : IN STD_LOGIC;
    ddr4_reset_n : IN STD_LOGIC;
    ddr4_alert_n : OUT STD_LOGIC;
    ddr4_act_n : IN STD_LOGIC;
    ddr4_out_adr : OUT STD_LOGIC_VECTOR(16 DOWNTO 0);
    ddr4_out_ba : OUT STD_LOGIC_VECTOR(1 DOWNTO 0);
    ddr4_out_bg : OUT STD_LOGIC_VECTOR(1 DOWNTO 0);
    ddr4_out_cke : OUT STD_LOGIC_VECTOR(0 DOWNTO 0);
    ddr4_out_ck_t : OUT STD_LOGIC_VECTOR(0 DOWNTO 0);
    ddr4_out_ck_c : OUT STD_LOGIC_VECTOR(0 DOWNTO 0);
    ddr4_out_cs_n : OUT STD_LOGIC_VECTOR(0 DOWNTO 0);
    ddr4_out_dm_dbi_n : INOUT STD_LOGIC_VECTOR(7 DOWNTO 0);
    ddr4_out_dq : INOUT STD_LOGIC_VECTOR(63 DOWNTO 0);
    ddr4_out_dqs_c : INOUT STD_LOGIC_VECTOR(7 DOWNTO 0);
    ddr4_out_dqs_t : INOUT STD_LOGIC_VECTOR(7 DOWNTO 0);
    ddr4_out_odt : OUT STD_LOGIC_VECTOR(0 DOWNTO 0);
    ddr4_out_parity : OUT STD_LOGIC;
    ddr4_out_reset_n : OUT STD_LOGIC;
    ddr4_out_alert_n : IN STD_LOGIC;
    ddr4_out_act_n : OUT STD_LOGIC 
  );
END COMPONENT;
-- COMP_TAG_END ------ End COMPONENT Declaration ------------

-- The following code must appear in the VHDL architecture
-- body. Substitute your own instance name and net names.

------------- Begin Cut here for INSTANTIATION Template ----- INST_TAG
your_instance_name : ddr_responder_0
  PORT MAP (
    ddr4_adr => ddr4_adr,
    ddr4_ba => ddr4_ba,
    ddr4_bg => ddr4_bg,
    ddr4_cke => ddr4_cke,
    ddr4_ck_t => ddr4_ck_t,
    ddr4_ck_c => ddr4_ck_c,
    ddr4_cs_n => ddr4_cs_n,
    ddr4_dm_dbi_n => ddr4_dm_dbi_n,
    ddr4_dq => ddr4_dq,
    ddr4_dqs_c => ddr4_dqs_c,
    ddr4_dqs_t => ddr4_dqs_t,
    ddr4_odt => ddr4_odt,
    ddr4_parity => ddr4_parity,
    ddr4_reset_n => ddr4_reset_n,
    ddr4_alert_n => ddr4_alert_n,
    ddr4_act_n => ddr4_act_n,
    ddr4_out_adr => ddr4_out_adr,
    ddr4_out_ba => ddr4_out_ba,
    ddr4_out_bg => ddr4_out_bg,
    ddr4_out_cke => ddr4_out_cke,
    ddr4_out_ck_t => ddr4_out_ck_t,
    ddr4_out_ck_c => ddr4_out_ck_c,
    ddr4_out_cs_n => ddr4_out_cs_n,
    ddr4_out_dm_dbi_n => ddr4_out_dm_dbi_n,
    ddr4_out_dq => ddr4_out_dq,
    ddr4_out_dqs_c => ddr4_out_dqs_c,
    ddr4_out_dqs_t => ddr4_out_dqs_t,
    ddr4_out_odt => ddr4_out_odt,
    ddr4_out_parity => ddr4_out_parity,
    ddr4_out_reset_n => ddr4_out_reset_n,
    ddr4_out_alert_n => ddr4_out_alert_n,
    ddr4_out_act_n => ddr4_out_act_n
  );
-- INST_TAG_END ------ End INSTANTIATION Template ---------

-- You must compile the wrapper file ddr_responder_0.vhd when simulating
-- the core, ddr_responder_0. When compiling the wrapper file, be sure to
-- reference the VHDL simulation library.



