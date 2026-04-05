module vck190_yolov5_top #(
    parameter ADDR_W = 32,
    parameter DATA_W = 512,
    parameter ID_W = 16,
    parameter IMG_W = 16,
    parameter IMG_H = 16,
    parameter MAX_IN_CH = 64,
    parameter MAX_OUT_CH = 64
)(
    input  wire start,
    input  wire pl_clk0,
    input  wire pl_resetn0,
    output wire done,
    output wire ddr4_dimm1_act_n,
    output wire [16:0] ddr4_dimm1_adr,
    output wire [1:0] ddr4_dimm1_ba,
    output wire [1:0] ddr4_dimm1_bg,
    output wire ddr4_dimm1_ck_c,
    output wire ddr4_dimm1_ck_t,
    output wire ddr4_dimm1_cke,
    output wire ddr4_dimm1_cs_n,
    inout  wire [7:0] ddr4_dimm1_dm_n,
    inout  wire [63:0] ddr4_dimm1_dq,
    inout  wire [7:0] ddr4_dimm1_dqs_c,
    inout  wire [7:0] ddr4_dimm1_dqs_t,
    output wire ddr4_dimm1_odt,
    output wire ddr4_dimm1_reset_n
);
    import yolo_fpga_pkg::*;

    localparam int NOC_ADDR_W = 64;
    localparam int NOC_ID_W = 16;
    localparam [3:0] AXI_CACHE_ATTR = 4'b0011;
    localparam [2:0] AXI_PROT_ATTR  = 3'b000;
    localparam [3:0] AXI_QOS_ATTR   = 4'b0000;
    localparam [3:0] AXI_REGION_ATTR = 4'b0000;

    wire [0:0] ddr4_dimm1_act_n_i;
    wire [0:0] ddr4_dimm1_ck_c_i;
    wire [0:0] ddr4_dimm1_ck_t_i;
    wire [0:0] ddr4_dimm1_cke_i;
    wire [0:0] ddr4_dimm1_cs_n_i;
    wire [0:0] ddr4_dimm1_odt_i;
    wire [0:0] ddr4_dimm1_reset_n_i;

    wire clk;
    wire rst_n;

    layer_desc_t scheduler_desc;
    layer_desc_t scheduler_lookahead_desc;
    wire scheduler_valid;
    wire scheduler_lookahead_valid;
    wire scheduler_accept;
    wire scheduler_done;

    wire accelerator_done;
    wire active_bank_sel;
    wire weight_load_bank_sel;
    wire fmap_load_bank_sel;
    wire fmap_store_bank_sel;
    wire weight_start;
    wire weight_busy;
    wire weight_done;
    wire fmap_load_start;
    wire fmap_store_start;
    wire fmap_load_busy;
    wire fmap_load_done;
    wire fmap_store_busy;
    wire fmap_store_done;
    wire conv_start;
    wire conv_done;
    wire [3:0] conv_stride_cfg;

    wire [ADDR_W-1:0] weight_base_addr;
    wire [ADDR_W-1:0] weight_param_addr;
    wire weight_quant_enable;
    wire signed [7:0] weight_qmin;
    wire signed [7:0] weight_qmax;
    wire [15:0] weight_in_ch_cfg;
    wire [15:0] weight_out_ch_cfg;
    wire [3:0]  weight_kernel_cfg;
    wire [ADDR_W-1:0] fmap_src_addr;
    wire [ADDR_W-1:0] fmap_src1_addr;
    wire [ADDR_W-1:0] fmap_src2_addr;
    wire [ADDR_W-1:0] fmap_dst_addr;
    wire [15:0] fmap_in_ch_cfg;
    wire [15:0] fmap_out_ch_cfg;
    wire [1:0]  fmap_num_inputs;
    wire [7:0]  fmap_layer_id;
    wire [7:0]  fmap_output_shift;
    wire [2:0]  fmap_op_type;
    wire fmap_bypass_store;
    wire fmap_frame_stream_enable;
    wire fmap_conv_quant_enable;
    wire signed [7:0] fmap_conv_qmin;
    wire signed [7:0] fmap_conv_qmax;
    wire frame_pixel_valid;
    wire frame_pixel_ready;
    wire [7:0] frame_pixel_in [0:2];

    wire weight_rd_cmd_valid;
    wire weight_rd_cmd_ready;
    wire [ADDR_W-1:0] weight_rd_cmd_addr;
    wire [15:0] weight_rd_cmd_beats;
    wire weight_rd_data_valid;
    wire weight_rd_data_ready;
    wire [DATA_W-1:0] weight_rd_data;
    wire weight_rd_data_last;

    wire fmap_rd_cmd_valid;
    wire fmap_rd_cmd_ready;
    wire [ADDR_W-1:0] fmap_rd_cmd_addr;
    wire [15:0] fmap_rd_cmd_beats;
    wire fmap_rd_data_valid;
    wire fmap_rd_data_ready;
    wire [DATA_W-1:0] fmap_rd_data;
    wire fmap_rd_data_last;

    wire fmap_wr_cmd_valid;
    wire fmap_wr_cmd_ready;
    wire [ADDR_W-1:0] fmap_wr_cmd_addr;
    wire [15:0] fmap_wr_cmd_beats;
    wire [DATA_W-1:0] fmap_wr_data;
    wire [DATA_W/8-1:0] fmap_wr_strb;
    wire fmap_wr_data_valid;
    wire fmap_wr_data_ready;
    wire fmap_wr_data_last;
    wire fmap_wr_done;

    wire [NOC_ID_W-1:0] wgt_axi_awid;
    wire [NOC_ADDR_W-1:0] wgt_axi_awaddr;
    wire [7:0] wgt_axi_awlen;
    wire [2:0] wgt_axi_awsize;
    wire [1:0] wgt_axi_awburst;
    wire wgt_axi_awvalid;
    wire wgt_axi_awready;
    wire [DATA_W-1:0] wgt_axi_wdata;
    wire [DATA_W/8-1:0] wgt_axi_wstrb;
    wire wgt_axi_wlast;
    wire wgt_axi_wvalid;
    wire wgt_axi_wready;
    wire [NOC_ID_W-1:0] wgt_axi_bid;
    wire [1:0] wgt_axi_bresp;
    wire wgt_axi_bvalid;
    wire wgt_axi_bready;
    wire [NOC_ID_W-1:0] wgt_axi_arid;
    wire [NOC_ADDR_W-1:0] wgt_axi_araddr;
    wire [7:0] wgt_axi_arlen;
    wire [2:0] wgt_axi_arsize;
    wire [1:0] wgt_axi_arburst;
    wire wgt_axi_arvalid;
    wire wgt_axi_arready;
    wire [NOC_ID_W-1:0] wgt_axi_rid;
    wire [DATA_W-1:0] wgt_axi_rdata;
    wire [1:0] wgt_axi_rresp;
    wire wgt_axi_rlast;
    wire wgt_axi_rvalid;
    wire wgt_axi_rready;

    wire [NOC_ID_W-1:0] fmap_rd_axi_awid;
    wire [NOC_ADDR_W-1:0] fmap_rd_axi_awaddr;
    wire [7:0] fmap_rd_axi_awlen;
    wire [2:0] fmap_rd_axi_awsize;
    wire [1:0] fmap_rd_axi_awburst;
    wire fmap_rd_axi_awvalid;
    wire fmap_rd_axi_awready;
    wire [DATA_W-1:0] fmap_rd_axi_wdata;
    wire [DATA_W/8-1:0] fmap_rd_axi_wstrb;
    wire fmap_rd_axi_wlast;
    wire fmap_rd_axi_wvalid;
    wire fmap_rd_axi_wready;
    wire [NOC_ID_W-1:0] fmap_rd_axi_bid;
    wire [1:0] fmap_rd_axi_bresp;
    wire fmap_rd_axi_bvalid;
    wire fmap_rd_axi_bready;
    wire [NOC_ID_W-1:0] fmap_rd_axi_arid;
    wire [NOC_ADDR_W-1:0] fmap_rd_axi_araddr;
    wire [7:0] fmap_rd_axi_arlen;
    wire [2:0] fmap_rd_axi_arsize;
    wire [1:0] fmap_rd_axi_arburst;
    wire fmap_rd_axi_arvalid;
    wire fmap_rd_axi_arready;
    wire [NOC_ID_W-1:0] fmap_rd_axi_rid;
    wire [DATA_W-1:0] fmap_rd_axi_rdata;
    wire [1:0] fmap_rd_axi_rresp;
    wire fmap_rd_axi_rlast;
    wire fmap_rd_axi_rvalid;
    wire fmap_rd_axi_rready;

    wire [NOC_ID_W-1:0] fmap_wr_axi_awid;
    wire [NOC_ADDR_W-1:0] fmap_wr_axi_awaddr;
    wire [7:0] fmap_wr_axi_awlen;
    wire [2:0] fmap_wr_axi_awsize;
    wire [1:0] fmap_wr_axi_awburst;
    wire fmap_wr_axi_awvalid;
    wire fmap_wr_axi_awready;
    wire [DATA_W-1:0] fmap_wr_axi_wdata;
    wire [DATA_W/8-1:0] fmap_wr_axi_wstrb;
    wire fmap_wr_axi_wlast;
    wire fmap_wr_axi_wvalid;
    wire fmap_wr_axi_wready;
    wire [NOC_ID_W-1:0] fmap_wr_axi_bid;
    wire [1:0] fmap_wr_axi_bresp;
    wire fmap_wr_axi_bvalid;
    wire fmap_wr_axi_bready;
    wire [NOC_ID_W-1:0] fmap_wr_axi_arid;
    wire [NOC_ADDR_W-1:0] fmap_wr_axi_araddr;
    wire [7:0] fmap_wr_axi_arlen;
    wire [2:0] fmap_wr_axi_arsize;
    wire [1:0] fmap_wr_axi_arburst;
    wire fmap_wr_axi_arvalid;
    wire fmap_wr_axi_arready;
    wire [NOC_ID_W-1:0] fmap_wr_axi_rid;
    wire [DATA_W-1:0] fmap_wr_axi_rdata;
    wire [1:0] fmap_wr_axi_rresp;
    wire fmap_wr_axi_rlast;
    wire fmap_wr_axi_rvalid;
    wire fmap_wr_axi_rready;

    wire signed [7:0] image_tile [0:MAX_IN_CH-1][0:IMG_H-1][0:IMG_W-1];
    wire signed [7:0] weight_tile [0:MAX_OUT_CH-1][0:MAX_IN_CH-1][0:MAX_KERNEL_ELEMS-1];
    wire signed [31:0] bias_tile [0:MAX_OUT_CH-1];
    wire signed [15:0] requant_m_tile [0:MAX_OUT_CH-1];
    wire signed [7:0] requant_n_tile [0:MAX_OUT_CH-1];
    wire signed [31:0] conv_out [0:MAX_OUT_CH-1];
    wire conv_valid;
    wire [15:0] conv_x;
    wire [15:0] conv_y;

    assign clk = pl_clk0;
    assign rst_n = pl_resetn0;
    assign done = accelerator_done;
    assign ddr4_dimm1_act_n   = ddr4_dimm1_act_n_i[0];
    assign ddr4_dimm1_ck_c    = ddr4_dimm1_ck_c_i[0];
    assign ddr4_dimm1_ck_t    = ddr4_dimm1_ck_t_i[0];
    assign ddr4_dimm1_cke     = ddr4_dimm1_cke_i[0];
    assign ddr4_dimm1_cs_n    = ddr4_dimm1_cs_n_i[0];
    assign ddr4_dimm1_odt     = ddr4_dimm1_odt_i[0];
    assign ddr4_dimm1_reset_n = ddr4_dimm1_reset_n_i[0];

    graph_scheduler u_scheduler (
        .clk(clk),
        .rst_n(rst_n),
        .start(start),
        .layer_valid(scheduler_valid),
        .layer_accept(scheduler_accept),
        .layer_desc(scheduler_desc),
        .lookahead_valid(scheduler_lookahead_valid),
        .lookahead_desc(scheduler_lookahead_desc),
        .done(scheduler_done)
    );

    host_control #(
        .ADDR_W(ADDR_W),
        .DATA_W(DATA_W),
        .IMG_W(IMG_W),
        .IMG_H(IMG_H),
        .MAX_IN_CH(MAX_IN_CH),
        .MAX_OUT_CH(MAX_OUT_CH)
    ) u_host_control (
        .clk(clk),
        .rst_n(rst_n),
        .scheduler_valid(scheduler_valid),
        .scheduler_accept(scheduler_accept),
        .scheduler_desc(scheduler_desc),
        .scheduler_lookahead_valid(scheduler_lookahead_valid),
        .scheduler_lookahead_desc(scheduler_lookahead_desc),
        .scheduler_done(scheduler_done),
        .accelerator_done(accelerator_done),
        .active_bank_sel(active_bank_sel),
        .weight_load_bank_sel(weight_load_bank_sel),
        .fmap_load_bank_sel(fmap_load_bank_sel),
        .fmap_store_bank_sel(fmap_store_bank_sel),
        .weight_start(weight_start),
        .weight_done(weight_done),
        .fmap_load_start(fmap_load_start),
        .fmap_store_start(fmap_store_start),
        .fmap_load_done(fmap_load_done),
        .fmap_store_done(fmap_store_done),
        .conv_start(conv_start),
        .conv_done(conv_done),
        .conv_stride_cfg(conv_stride_cfg),
        .weight_base_addr(weight_base_addr),
        .weight_param_addr(weight_param_addr),
        .weight_quant_enable(weight_quant_enable),
        .weight_qmin(weight_qmin),
        .weight_qmax(weight_qmax),
        .weight_in_ch_cfg(weight_in_ch_cfg),
        .weight_out_ch_cfg(weight_out_ch_cfg),
        .weight_kernel_cfg(weight_kernel_cfg),
        .fmap_src_addr(fmap_src_addr),
        .fmap_src1_addr(fmap_src1_addr),
        .fmap_src2_addr(fmap_src2_addr),
        .fmap_dst_addr(fmap_dst_addr),
        .fmap_in_ch_cfg(fmap_in_ch_cfg),
        .fmap_out_ch_cfg(fmap_out_ch_cfg),
        .fmap_num_inputs(fmap_num_inputs),
        .fmap_layer_id(fmap_layer_id),
        .fmap_output_shift(fmap_output_shift),
        .fmap_op_type(fmap_op_type),
        .fmap_bypass_store(fmap_bypass_store),
        .fmap_frame_stream_enable(fmap_frame_stream_enable),
        .fmap_conv_quant_enable(fmap_conv_quant_enable),
        .fmap_conv_qmin(fmap_conv_qmin),
        .fmap_conv_qmax(fmap_conv_qmax)
    );

    weight_reader #(
        .ADDR_W(ADDR_W),
        .DATA_W(DATA_W),
        .MAX_IN_CH(MAX_IN_CH),
        .MAX_OUT_CH(MAX_OUT_CH)
    ) u_weight_reader (
        .clk(clk),
        .rst_n(rst_n),
        .start(weight_start),
        .load_bank_sel(weight_load_bank_sel),
        .active_bank_sel(active_bank_sel),
        .base_addr(weight_base_addr),
        .param_addr(weight_param_addr),
        .quant_params_enable(weight_quant_enable),
        .in_ch_cfg(weight_in_ch_cfg),
        .out_ch_cfg(weight_out_ch_cfg),
        .kernel_cfg(weight_kernel_cfg),
        .busy(weight_busy),
        .done(weight_done),
        .rd_cmd_valid(weight_rd_cmd_valid),
        .rd_cmd_ready(weight_rd_cmd_ready),
        .rd_cmd_addr(weight_rd_cmd_addr),
        .rd_cmd_beats(weight_rd_cmd_beats),
        .rd_data_valid(weight_rd_data_valid),
        .rd_data_ready(weight_rd_data_ready),
        .rd_data(weight_rd_data),
        .rd_data_last(weight_rd_data_last),
        .weight_tile(weight_tile),
        .bias_tile(bias_tile),
        .requant_m_tile(requant_m_tile),
        .requant_n_tile(requant_n_tile)
    );

    feature_map_pool #(
        .ADDR_W(ADDR_W),
        .DATA_W(DATA_W),
        .IMG_W(IMG_W),
        .IMG_H(IMG_H),
        .MAX_IN_CH(MAX_IN_CH),
        .MAX_OUT_CH(MAX_OUT_CH)
    ) u_feature_map_pool (
        .clk(clk),
        .rst_n(rst_n),
        .load_start(fmap_load_start),
        .load_bank_sel(fmap_load_bank_sel),
        .store_start(fmap_store_start),
        .store_bank_sel(fmap_store_bank_sel),
        .conv_start(conv_start),
        .active_bank_sel(active_bank_sel),
        .src_addr(fmap_src_addr),
        .src1_addr(fmap_src1_addr),
        .src2_addr(fmap_src2_addr),
        .dst_addr(fmap_dst_addr),
        .in_ch_cfg(fmap_in_ch_cfg),
        .out_ch_cfg(fmap_out_ch_cfg),
        .num_inputs(fmap_num_inputs),
        .layer_id(fmap_layer_id),
        .output_shift(fmap_output_shift),
        .op_type(fmap_op_type),
        .bypass_store(fmap_bypass_store),
        .frame_stream_enable(fmap_frame_stream_enable),
        .conv_quant_enable(fmap_conv_quant_enable),
        .conv_qmin(fmap_conv_qmin),
        .conv_qmax(fmap_conv_qmax),
        .load_busy(fmap_load_busy),
        .load_done(fmap_load_done),
        .store_busy(fmap_store_busy),
        .store_done(fmap_store_done),
        .rd_cmd_valid(fmap_rd_cmd_valid),
        .rd_cmd_ready(fmap_rd_cmd_ready),
        .rd_cmd_addr(fmap_rd_cmd_addr),
        .rd_cmd_beats(fmap_rd_cmd_beats),
        .rd_data_valid(fmap_rd_data_valid),
        .rd_data_ready(fmap_rd_data_ready),
        .rd_data(fmap_rd_data),
        .rd_data_last(fmap_rd_data_last),
        .wr_cmd_valid(fmap_wr_cmd_valid),
        .wr_cmd_ready(fmap_wr_cmd_ready),
        .wr_cmd_addr(fmap_wr_cmd_addr),
        .wr_cmd_beats(fmap_wr_cmd_beats),
        .wr_data(fmap_wr_data),
        .wr_strb(fmap_wr_strb),
        .wr_data_valid(fmap_wr_data_valid),
        .wr_data_ready(fmap_wr_data_ready),
        .wr_data_last(fmap_wr_data_last),
        .wr_done(fmap_wr_done),
        .image_tile(image_tile),
        .conv_valid(conv_valid),
        .conv_x(conv_x),
        .conv_y(conv_y),
        .conv_out(conv_out),
        .conv_bias(bias_tile),
        .conv_requant_m(requant_m_tile),
        .conv_requant_n(requant_n_tile),
        .frame_pixel_valid(frame_pixel_valid),
        .frame_pixel_ready(frame_pixel_ready),
        .frame_pixel_in(frame_pixel_in)
    );

    conv #(
        .IMG_W(IMG_W),
        .IMG_H(IMG_H),
        .CHANNELS(MAX_IN_CH),
        .OUT_CHANNELS(MAX_OUT_CH),
        .KERNEL_ELEMS(MAX_KERNEL_ELEMS)
    ) u_conv (
        .clk(clk),
        .rst_n(rst_n),
        .start(conv_start),
        .kernel_cfg(weight_kernel_cfg),
        .stride_cfg(conv_stride_cfg),
        .image_in(image_tile),
        .frame_stream_enable(fmap_frame_stream_enable),
        .frame_pixel_valid(frame_pixel_valid),
        .frame_pixel_ready(frame_pixel_ready),
        .frame_pixel_in(frame_pixel_in),
        .weight_in(weight_tile),
        .conv_out(conv_out),
        .valid_out(conv_valid),
        .out_x(conv_x),
        .out_y(conv_y),
        .done(conv_done)
    );

    axi4_noc_master #(
        .ADDR_W(NOC_ADDR_W),
        .DATA_W(DATA_W),
        .ID_W(NOC_ID_W)
    ) u_wgt_axi (
        .clk(clk),
        .rst_n(rst_n),
        .rd_cmd_valid(weight_rd_cmd_valid),
        .rd_cmd_ready(weight_rd_cmd_ready),
        .rd_cmd_addr({{(NOC_ADDR_W-ADDR_W){1'b0}}, weight_rd_cmd_addr}),
        .rd_cmd_beats(weight_rd_cmd_beats),
        .rd_data_valid(weight_rd_data_valid),
        .rd_data_ready(weight_rd_data_ready),
        .rd_data(weight_rd_data),
        .rd_data_last(weight_rd_data_last),
        .wr_cmd_valid(1'b0),
        .wr_cmd_ready(),
        .wr_cmd_addr('0),
        .wr_cmd_beats(16'd0),
        .wr_data('0),
        .wr_strb('0),
        .wr_data_valid(1'b0),
        .wr_data_ready(),
        .wr_data_last(1'b0),
        .wr_done(),
        .m_axi_awid(wgt_axi_awid),
        .m_axi_awaddr(wgt_axi_awaddr),
        .m_axi_awlen(wgt_axi_awlen),
        .m_axi_awsize(wgt_axi_awsize),
        .m_axi_awburst(wgt_axi_awburst),
        .m_axi_awvalid(wgt_axi_awvalid),
        .m_axi_awready(wgt_axi_awready),
        .m_axi_wdata(wgt_axi_wdata),
        .m_axi_wstrb(wgt_axi_wstrb),
        .m_axi_wlast(wgt_axi_wlast),
        .m_axi_wvalid(wgt_axi_wvalid),
        .m_axi_wready(wgt_axi_wready),
        .m_axi_bid(wgt_axi_bid),
        .m_axi_bresp(wgt_axi_bresp),
        .m_axi_bvalid(wgt_axi_bvalid),
        .m_axi_bready(wgt_axi_bready),
        .m_axi_arid(wgt_axi_arid),
        .m_axi_araddr(wgt_axi_araddr),
        .m_axi_arlen(wgt_axi_arlen),
        .m_axi_arsize(wgt_axi_arsize),
        .m_axi_arburst(wgt_axi_arburst),
        .m_axi_arvalid(wgt_axi_arvalid),
        .m_axi_arready(wgt_axi_arready),
        .m_axi_rid(wgt_axi_rid),
        .m_axi_rdata(wgt_axi_rdata),
        .m_axi_rresp(wgt_axi_rresp),
        .m_axi_rlast(wgt_axi_rlast),
        .m_axi_rvalid(wgt_axi_rvalid),
        .m_axi_rready(wgt_axi_rready)
    );

    axi4_noc_master #(
        .ADDR_W(NOC_ADDR_W),
        .DATA_W(DATA_W),
        .ID_W(NOC_ID_W)
    ) u_fmap_rd_axi (
        .clk(clk),
        .rst_n(rst_n),
        .rd_cmd_valid(fmap_rd_cmd_valid),
        .rd_cmd_ready(fmap_rd_cmd_ready),
        .rd_cmd_addr({{(NOC_ADDR_W-ADDR_W){1'b0}}, fmap_rd_cmd_addr}),
        .rd_cmd_beats(fmap_rd_cmd_beats),
        .rd_data_valid(fmap_rd_data_valid),
        .rd_data_ready(fmap_rd_data_ready),
        .rd_data(fmap_rd_data),
        .rd_data_last(fmap_rd_data_last),
        .wr_cmd_valid(1'b0),
        .wr_cmd_ready(),
        .wr_cmd_addr('0),
        .wr_cmd_beats(16'd0),
        .wr_data('0),
        .wr_strb('0),
        .wr_data_valid(1'b0),
        .wr_data_ready(),
        .wr_data_last(1'b0),
        .wr_done(),
        .m_axi_awid(fmap_rd_axi_awid),
        .m_axi_awaddr(fmap_rd_axi_awaddr),
        .m_axi_awlen(fmap_rd_axi_awlen),
        .m_axi_awsize(fmap_rd_axi_awsize),
        .m_axi_awburst(fmap_rd_axi_awburst),
        .m_axi_awvalid(fmap_rd_axi_awvalid),
        .m_axi_awready(fmap_rd_axi_awready),
        .m_axi_wdata(fmap_rd_axi_wdata),
        .m_axi_wstrb(fmap_rd_axi_wstrb),
        .m_axi_wlast(fmap_rd_axi_wlast),
        .m_axi_wvalid(fmap_rd_axi_wvalid),
        .m_axi_wready(fmap_rd_axi_wready),
        .m_axi_bid(fmap_rd_axi_bid),
        .m_axi_bresp(fmap_rd_axi_bresp),
        .m_axi_bvalid(fmap_rd_axi_bvalid),
        .m_axi_bready(fmap_rd_axi_bready),
        .m_axi_arid(fmap_rd_axi_arid),
        .m_axi_araddr(fmap_rd_axi_araddr),
        .m_axi_arlen(fmap_rd_axi_arlen),
        .m_axi_arsize(fmap_rd_axi_arsize),
        .m_axi_arburst(fmap_rd_axi_arburst),
        .m_axi_arvalid(fmap_rd_axi_arvalid),
        .m_axi_arready(fmap_rd_axi_arready),
        .m_axi_rid(fmap_rd_axi_rid),
        .m_axi_rdata(fmap_rd_axi_rdata),
        .m_axi_rresp(fmap_rd_axi_rresp),
        .m_axi_rlast(fmap_rd_axi_rlast),
        .m_axi_rvalid(fmap_rd_axi_rvalid),
        .m_axi_rready(fmap_rd_axi_rready)
    );

    axi4_noc_master #(
        .ADDR_W(NOC_ADDR_W),
        .DATA_W(DATA_W),
        .ID_W(NOC_ID_W)
    ) u_fmap_wr_axi (
        .clk(clk),
        .rst_n(rst_n),
        .rd_cmd_valid(1'b0),
        .rd_cmd_ready(),
        .rd_cmd_addr('0),
        .rd_cmd_beats(16'd0),
        .rd_data_valid(),
        .rd_data_ready(1'b0),
        .rd_data(),
        .rd_data_last(),
        .wr_cmd_valid(fmap_wr_cmd_valid),
        .wr_cmd_ready(fmap_wr_cmd_ready),
        .wr_cmd_addr({{(NOC_ADDR_W-ADDR_W){1'b0}}, fmap_wr_cmd_addr}),
        .wr_cmd_beats(fmap_wr_cmd_beats),
        .wr_data(fmap_wr_data),
        .wr_strb(fmap_wr_strb),
        .wr_data_valid(fmap_wr_data_valid),
        .wr_data_ready(fmap_wr_data_ready),
        .wr_data_last(fmap_wr_data_last),
        .wr_done(fmap_wr_done),
        .m_axi_awid(fmap_wr_axi_awid),
        .m_axi_awaddr(fmap_wr_axi_awaddr),
        .m_axi_awlen(fmap_wr_axi_awlen),
        .m_axi_awsize(fmap_wr_axi_awsize),
        .m_axi_awburst(fmap_wr_axi_awburst),
        .m_axi_awvalid(fmap_wr_axi_awvalid),
        .m_axi_awready(fmap_wr_axi_awready),
        .m_axi_wdata(fmap_wr_axi_wdata),
        .m_axi_wstrb(fmap_wr_axi_wstrb),
        .m_axi_wlast(fmap_wr_axi_wlast),
        .m_axi_wvalid(fmap_wr_axi_wvalid),
        .m_axi_wready(fmap_wr_axi_wready),
        .m_axi_bid(fmap_wr_axi_bid),
        .m_axi_bresp(fmap_wr_axi_bresp),
        .m_axi_bvalid(fmap_wr_axi_bvalid),
        .m_axi_bready(fmap_wr_axi_bready),
        .m_axi_arid(fmap_wr_axi_arid),
        .m_axi_araddr(fmap_wr_axi_araddr),
        .m_axi_arlen(fmap_wr_axi_arlen),
        .m_axi_arsize(fmap_wr_axi_arsize),
        .m_axi_arburst(fmap_wr_axi_arburst),
        .m_axi_arvalid(fmap_wr_axi_arvalid),
        .m_axi_arready(fmap_wr_axi_arready),
        .m_axi_rid(fmap_wr_axi_rid),
        .m_axi_rdata(fmap_wr_axi_rdata),
        .m_axi_rresp(fmap_wr_axi_rresp),
        .m_axi_rlast(fmap_wr_axi_rlast),
        .m_axi_rvalid(fmap_wr_axi_rvalid),
        .m_axi_rready(fmap_wr_axi_rready)
    );

    vck190_noc_ddr_bd_wrapper u_noc_ddr_bd (
        .S_AXI_WGT_araddr(wgt_axi_araddr),
        .S_AXI_WGT_arburst(wgt_axi_arburst),
        .S_AXI_WGT_arcache(AXI_CACHE_ATTR),
        .S_AXI_WGT_arid(wgt_axi_arid),
        .S_AXI_WGT_arlen(wgt_axi_arlen),
        .S_AXI_WGT_arlock(1'b0),
        .S_AXI_WGT_arprot(AXI_PROT_ATTR),
        .S_AXI_WGT_arqos(AXI_QOS_ATTR),
        .S_AXI_WGT_arready(wgt_axi_arready),
        .S_AXI_WGT_arregion(AXI_REGION_ATTR),
        .S_AXI_WGT_arsize(wgt_axi_arsize),
        .S_AXI_WGT_arvalid(wgt_axi_arvalid),
        .S_AXI_WGT_awaddr(wgt_axi_awaddr),
        .S_AXI_WGT_awburst(wgt_axi_awburst),
        .S_AXI_WGT_awcache(AXI_CACHE_ATTR),
        .S_AXI_WGT_awid(wgt_axi_awid),
        .S_AXI_WGT_awlen(wgt_axi_awlen),
        .S_AXI_WGT_awlock(1'b0),
        .S_AXI_WGT_awprot(AXI_PROT_ATTR),
        .S_AXI_WGT_awqos(AXI_QOS_ATTR),
        .S_AXI_WGT_awready(wgt_axi_awready),
        .S_AXI_WGT_awregion(AXI_REGION_ATTR),
        .S_AXI_WGT_awsize(wgt_axi_awsize),
        .S_AXI_WGT_awvalid(wgt_axi_awvalid),
        .S_AXI_WGT_bid(wgt_axi_bid),
        .S_AXI_WGT_bready(wgt_axi_bready),
        .S_AXI_WGT_bresp(wgt_axi_bresp),
        .S_AXI_WGT_bvalid(wgt_axi_bvalid),
        .S_AXI_WGT_rdata(wgt_axi_rdata),
        .S_AXI_WGT_rid(wgt_axi_rid),
        .S_AXI_WGT_rlast(wgt_axi_rlast),
        .S_AXI_WGT_rready(wgt_axi_rready),
        .S_AXI_WGT_rresp(wgt_axi_rresp),
        .S_AXI_WGT_rvalid(wgt_axi_rvalid),
        .S_AXI_WGT_wdata(wgt_axi_wdata),
        .S_AXI_WGT_wlast(wgt_axi_wlast),
        .S_AXI_WGT_wready(wgt_axi_wready),
        .S_AXI_WGT_wstrb(wgt_axi_wstrb),
        .S_AXI_WGT_wvalid(wgt_axi_wvalid),

        .S_AXI_FMAP_RD_araddr(fmap_rd_axi_araddr),
        .S_AXI_FMAP_RD_arburst(fmap_rd_axi_arburst),
        .S_AXI_FMAP_RD_arcache(AXI_CACHE_ATTR),
        .S_AXI_FMAP_RD_arid(fmap_rd_axi_arid),
        .S_AXI_FMAP_RD_arlen(fmap_rd_axi_arlen),
        .S_AXI_FMAP_RD_arlock(1'b0),
        .S_AXI_FMAP_RD_arprot(AXI_PROT_ATTR),
        .S_AXI_FMAP_RD_arqos(AXI_QOS_ATTR),
        .S_AXI_FMAP_RD_arready(fmap_rd_axi_arready),
        .S_AXI_FMAP_RD_arregion(AXI_REGION_ATTR),
        .S_AXI_FMAP_RD_arsize(fmap_rd_axi_arsize),
        .S_AXI_FMAP_RD_arvalid(fmap_rd_axi_arvalid),
        .S_AXI_FMAP_RD_awaddr(fmap_rd_axi_awaddr),
        .S_AXI_FMAP_RD_awburst(fmap_rd_axi_awburst),
        .S_AXI_FMAP_RD_awcache(AXI_CACHE_ATTR),
        .S_AXI_FMAP_RD_awid(fmap_rd_axi_awid),
        .S_AXI_FMAP_RD_awlen(fmap_rd_axi_awlen),
        .S_AXI_FMAP_RD_awlock(1'b0),
        .S_AXI_FMAP_RD_awprot(AXI_PROT_ATTR),
        .S_AXI_FMAP_RD_awqos(AXI_QOS_ATTR),
        .S_AXI_FMAP_RD_awready(fmap_rd_axi_awready),
        .S_AXI_FMAP_RD_awregion(AXI_REGION_ATTR),
        .S_AXI_FMAP_RD_awsize(fmap_rd_axi_awsize),
        .S_AXI_FMAP_RD_awvalid(fmap_rd_axi_awvalid),
        .S_AXI_FMAP_RD_bid(fmap_rd_axi_bid),
        .S_AXI_FMAP_RD_bready(fmap_rd_axi_bready),
        .S_AXI_FMAP_RD_bresp(fmap_rd_axi_bresp),
        .S_AXI_FMAP_RD_bvalid(fmap_rd_axi_bvalid),
        .S_AXI_FMAP_RD_rdata(fmap_rd_axi_rdata),
        .S_AXI_FMAP_RD_rid(fmap_rd_axi_rid),
        .S_AXI_FMAP_RD_rlast(fmap_rd_axi_rlast),
        .S_AXI_FMAP_RD_rready(fmap_rd_axi_rready),
        .S_AXI_FMAP_RD_rresp(fmap_rd_axi_rresp),
        .S_AXI_FMAP_RD_rvalid(fmap_rd_axi_rvalid),
        .S_AXI_FMAP_RD_wdata(fmap_rd_axi_wdata),
        .S_AXI_FMAP_RD_wlast(fmap_rd_axi_wlast),
        .S_AXI_FMAP_RD_wready(fmap_rd_axi_wready),
        .S_AXI_FMAP_RD_wstrb(fmap_rd_axi_wstrb),
        .S_AXI_FMAP_RD_wvalid(fmap_rd_axi_wvalid),

        .S_AXI_FMAP_WR_araddr(fmap_wr_axi_araddr),
        .S_AXI_FMAP_WR_arburst(fmap_wr_axi_arburst),
        .S_AXI_FMAP_WR_arcache(AXI_CACHE_ATTR),
        .S_AXI_FMAP_WR_arid(fmap_wr_axi_arid),
        .S_AXI_FMAP_WR_arlen(fmap_wr_axi_arlen),
        .S_AXI_FMAP_WR_arlock(1'b0),
        .S_AXI_FMAP_WR_arprot(AXI_PROT_ATTR),
        .S_AXI_FMAP_WR_arqos(AXI_QOS_ATTR),
        .S_AXI_FMAP_WR_arready(fmap_wr_axi_arready),
        .S_AXI_FMAP_WR_arregion(AXI_REGION_ATTR),
        .S_AXI_FMAP_WR_arsize(fmap_wr_axi_arsize),
        .S_AXI_FMAP_WR_arvalid(fmap_wr_axi_arvalid),
        .S_AXI_FMAP_WR_awaddr(fmap_wr_axi_awaddr),
        .S_AXI_FMAP_WR_awburst(fmap_wr_axi_awburst),
        .S_AXI_FMAP_WR_awcache(AXI_CACHE_ATTR),
        .S_AXI_FMAP_WR_awid(fmap_wr_axi_awid),
        .S_AXI_FMAP_WR_awlen(fmap_wr_axi_awlen),
        .S_AXI_FMAP_WR_awlock(1'b0),
        .S_AXI_FMAP_WR_awprot(AXI_PROT_ATTR),
        .S_AXI_FMAP_WR_awqos(AXI_QOS_ATTR),
        .S_AXI_FMAP_WR_awready(fmap_wr_axi_awready),
        .S_AXI_FMAP_WR_awregion(AXI_REGION_ATTR),
        .S_AXI_FMAP_WR_awsize(fmap_wr_axi_awsize),
        .S_AXI_FMAP_WR_awvalid(fmap_wr_axi_awvalid),
        .S_AXI_FMAP_WR_bid(fmap_wr_axi_bid),
        .S_AXI_FMAP_WR_bready(fmap_wr_axi_bready),
        .S_AXI_FMAP_WR_bresp(fmap_wr_axi_bresp),
        .S_AXI_FMAP_WR_bvalid(fmap_wr_axi_bvalid),
        .S_AXI_FMAP_WR_rdata(fmap_wr_axi_rdata),
        .S_AXI_FMAP_WR_rid(fmap_wr_axi_rid),
        .S_AXI_FMAP_WR_rlast(fmap_wr_axi_rlast),
        .S_AXI_FMAP_WR_rready(fmap_wr_axi_rready),
        .S_AXI_FMAP_WR_rresp(fmap_wr_axi_rresp),
        .S_AXI_FMAP_WR_rvalid(fmap_wr_axi_rvalid),
        .S_AXI_FMAP_WR_wdata(fmap_wr_axi_wdata),
        .S_AXI_FMAP_WR_wlast(fmap_wr_axi_wlast),
        .S_AXI_FMAP_WR_wready(fmap_wr_axi_wready),
        .S_AXI_FMAP_WR_wstrb(fmap_wr_axi_wstrb),
        .S_AXI_FMAP_WR_wvalid(fmap_wr_axi_wvalid),

        .ddr4_dimm1_act_n(ddr4_dimm1_act_n_i),
        .ddr4_dimm1_adr(ddr4_dimm1_adr),
        .ddr4_dimm1_ba(ddr4_dimm1_ba),
        .ddr4_dimm1_bg(ddr4_dimm1_bg),
        .ddr4_dimm1_ck_c(ddr4_dimm1_ck_c_i),
        .ddr4_dimm1_ck_t(ddr4_dimm1_ck_t_i),
        .ddr4_dimm1_cke(ddr4_dimm1_cke_i),
        .ddr4_dimm1_cs_n(ddr4_dimm1_cs_n_i),
        .ddr4_dimm1_dm_n(ddr4_dimm1_dm_n),
        .ddr4_dimm1_dq(ddr4_dimm1_dq),
        .ddr4_dimm1_dqs_c(ddr4_dimm1_dqs_c),
        .ddr4_dimm1_dqs_t(ddr4_dimm1_dqs_t),
        .ddr4_dimm1_odt(ddr4_dimm1_odt_i),
        .ddr4_dimm1_reset_n(ddr4_dimm1_reset_n_i),
        .pl_clk0(pl_clk0)
    );
endmodule
