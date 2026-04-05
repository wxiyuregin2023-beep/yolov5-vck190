module host_control #(
    parameter ADDR_W = 32,
    parameter DATA_W = 512,
    parameter IMG_W = 16,
    parameter IMG_H = 16,
    parameter MAX_IN_CH = 64,
    parameter MAX_OUT_CH = 64
)(
    input  wire clk,
    input  wire rst_n,
    input  wire scheduler_valid,
    output reg  scheduler_accept,
    input  wire yolo_fpga_pkg::layer_desc_t scheduler_desc,
    input  wire scheduler_lookahead_valid,
    input  wire yolo_fpga_pkg::layer_desc_t scheduler_lookahead_desc,
    input  wire scheduler_done,
    output reg  accelerator_done,
    output reg  active_bank_sel,
    output reg  weight_load_bank_sel,
    output reg  fmap_load_bank_sel,
    output reg  fmap_store_bank_sel,
    output reg  weight_start,
    input  wire weight_done,
    output reg  fmap_load_start,
    output reg  fmap_store_start,
    input  wire fmap_load_done,
    input  wire fmap_store_done,
    output reg  conv_start,
    input  wire conv_done,
    output reg  [3:0] conv_stride_cfg,
    output reg  [ADDR_W-1:0] weight_base_addr,
    output reg  [ADDR_W-1:0] weight_param_addr,
    output reg  weight_quant_enable,
    output reg signed [7:0] weight_qmin,
    output reg signed [7:0] weight_qmax,
    output reg  [15:0] weight_in_ch_cfg,
    output reg  [15:0] weight_out_ch_cfg,
    output reg  [3:0] weight_kernel_cfg,
    output reg  [ADDR_W-1:0] fmap_src_addr,
    output reg  [ADDR_W-1:0] fmap_src1_addr,
    output reg  [ADDR_W-1:0] fmap_src2_addr,
    output reg  [ADDR_W-1:0] fmap_dst_addr,
    output reg  [15:0] fmap_in_ch_cfg,
    output reg  [15:0] fmap_out_ch_cfg,
    output reg  [1:0] fmap_num_inputs,
    output reg  [7:0] fmap_layer_id,
    output reg  [7:0] fmap_output_shift,
    output reg  [2:0] fmap_op_type,
    output reg  fmap_bypass_store,
    output reg  fmap_frame_stream_enable,
    output reg  fmap_conv_quant_enable,
    output reg signed [7:0] fmap_conv_qmin,
    output reg signed [7:0] fmap_conv_qmax
);
    import yolo_fpga_pkg::*;

    typedef enum logic [2:0] {
        HC_IDLE        = 3'd0,
        HC_LOAD_FMAP   = 3'd1,
        HC_LOAD_WGT    = 3'd2,
        HC_RUN_CONV    = 3'd3,
        HC_STORE_FMAP  = 3'd4,
        HC_WAIT_READY  = 3'd5
    } hc_state_t;

    hc_state_t state;
    layer_desc_t active_desc;
    layer_desc_t prefetched_desc;
    reg prefetched_valid;
    reg prefetch_weight_busy;
    reg prefetch_weight_done;
    reg prefetch_fmap_busy;
    reg prefetch_fmap_done;
    reg prefetch_fmap_deferred;

    function automatic [15:0] clamp16(
        input [15:0] value,
        input integer limit
    );
        begin
            if (value > limit[15:0]) begin
                clamp16 = limit[15:0];
            end else if (value == 16'd0) begin
                clamp16 = 16'd1;
            end else begin
                clamp16 = value;
            end
        end
    endfunction

    function automatic logic layer_uses_conv(
        input op_type_t op_type
    );
        begin
            case (op_type)
                OP_CONV,
                OP_C3,
                OP_SPPF,
                OP_DETECT: layer_uses_conv = 1'b1;
                default:   layer_uses_conv = 1'b0;
            endcase
        end
    endfunction

    function automatic logic layer_has_exported_conv_quant(
        input layer_desc_t desc
    );
        begin
            layer_has_exported_conv_quant =
                ((desc.layer_id == 8'd1) ||
                 (desc.layer_id == 8'd2)) &&
                (desc.op_type == OP_CONV);
        end
    endfunction

    function automatic logic layer_uses_full_frame_stream(
        input layer_desc_t desc
    );
        begin
            layer_uses_full_frame_stream =
                (desc.layer_id == 8'd1) &&
                (desc.op_type == OP_CONV) &&
                (desc.kernel == 4'd6) &&
                (desc.stride == 4'd2) &&
                (desc.in_ch == 16'd3) &&
                (desc.out_ch == 16'd32);
        end
    endfunction

    function automatic [ADDR_W-1:0] layer_param_addr(
        input layer_desc_t desc
    );
        begin
            case (desc.layer_id)
                8'd1: layer_param_addr = DDR_PARAM_BASE_ADDR;
                8'd2: layer_param_addr = DDR_PARAM_BASE_ADDR + 32'h0000_00e0;
                default: layer_param_addr = '0;
            endcase
        end
    endfunction

    function automatic signed [7:0] layer_quant_qmin(
        input layer_desc_t desc
    );
        begin
            if (layer_has_exported_conv_quant(desc)) begin
                layer_quant_qmin = -8'sd16;
            end else begin
                layer_quant_qmin = -8'sd128;
            end
        end
    endfunction

    function automatic signed [7:0] layer_quant_qmax(
        input layer_desc_t desc
    );
        begin
            if (layer_has_exported_conv_quant(desc)) begin
                layer_quant_qmax = 8'sd15;
            end else begin
                layer_quant_qmax = 8'sd127;
            end
        end
    endfunction

    function automatic logic fmap_has_raw_hazard(
        input layer_desc_t current_desc,
        input layer_desc_t next_desc
    );
        begin
            fmap_has_raw_hazard = 1'b0;
            if ((next_desc.num_inputs >= 2'd1) &&
                (current_desc.dst_addr == next_desc.src_addr)) begin
                fmap_has_raw_hazard = 1'b1;
            end
            if ((next_desc.num_inputs >= 2'd2) &&
                (current_desc.dst_addr == next_desc.src1_addr)) begin
                fmap_has_raw_hazard = 1'b1;
            end
            if ((next_desc.num_inputs >= 2'd3) &&
                (current_desc.dst_addr == next_desc.src2_addr)) begin
                fmap_has_raw_hazard = 1'b1;
            end
        end
    endfunction

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state                <= HC_IDLE;
            scheduler_accept     <= 1'b0;
            accelerator_done     <= 1'b0;
            active_bank_sel      <= 1'b0;
            weight_load_bank_sel <= 1'b0;
            fmap_load_bank_sel   <= 1'b0;
            fmap_store_bank_sel  <= 1'b0;
            weight_start         <= 1'b0;
            fmap_load_start      <= 1'b0;
            fmap_store_start     <= 1'b0;
            conv_start           <= 1'b0;
            conv_stride_cfg      <= 4'd1;
            weight_base_addr     <= '0;
            weight_param_addr    <= '0;
            weight_quant_enable  <= 1'b0;
            weight_qmin          <= -8'sd128;
            weight_qmax          <= 8'sd127;
            weight_in_ch_cfg     <= '0;
            weight_out_ch_cfg    <= '0;
            weight_kernel_cfg    <= 4'd3;
            fmap_src_addr        <= '0;
            fmap_src1_addr       <= '0;
            fmap_src2_addr       <= '0;
            fmap_dst_addr        <= '0;
            fmap_in_ch_cfg       <= '0;
            fmap_out_ch_cfg      <= '0;
            fmap_num_inputs      <= 2'd1;
            fmap_layer_id        <= '0;
            fmap_output_shift    <= '0;
            fmap_op_type         <= OP_CONV;
            fmap_bypass_store    <= 1'b0;
            fmap_frame_stream_enable <= 1'b0;
            fmap_conv_quant_enable <= 1'b0;
            fmap_conv_qmin       <= -8'sd128;
            fmap_conv_qmax       <= 8'sd127;
            active_desc          <= default_desc();
            prefetched_desc      <= default_desc();
            prefetched_valid     <= 1'b0;
            prefetch_weight_busy <= 1'b0;
            prefetch_weight_done <= 1'b0;
            prefetch_fmap_busy   <= 1'b0;
            prefetch_fmap_done   <= 1'b0;
            prefetch_fmap_deferred <= 1'b0;
        end else begin
            scheduler_accept <= 1'b0;
            accelerator_done <= 1'b0;
            weight_start     <= 1'b0;
            fmap_load_start  <= 1'b0;
            fmap_store_start <= 1'b0;
            conv_start       <= 1'b0;

            if (prefetch_weight_busy && weight_done) begin
                prefetch_weight_busy <= 1'b0;
                prefetch_weight_done <= 1'b1;
            end

            if (prefetch_fmap_busy && fmap_load_done) begin
                prefetch_fmap_busy <= 1'b0;
                prefetch_fmap_done <= 1'b1;
            end

            if ((state != HC_IDLE) && !prefetched_valid && scheduler_lookahead_valid) begin
                prefetched_desc        <= scheduler_lookahead_desc;
                prefetched_valid       <= 1'b1;
                prefetch_weight_busy   <= 1'b0;
                prefetch_weight_done   <= !layer_uses_conv(scheduler_lookahead_desc.op_type);
                prefetch_fmap_busy     <= 1'b0;
                prefetch_fmap_done     <= 1'b0;
                prefetch_fmap_deferred <= fmap_has_raw_hazard(active_desc, scheduler_lookahead_desc);
            end

            case (state)
                HC_IDLE: begin
                    if (scheduler_valid) begin
                        active_desc          <= scheduler_desc;
                        prefetched_valid     <= 1'b0;
                        prefetch_weight_busy <= 1'b0;
                        prefetch_weight_done <= 1'b0;
                        prefetch_fmap_busy   <= 1'b0;
                        prefetch_fmap_done   <= 1'b0;
                        prefetch_fmap_deferred <= 1'b0;
                        weight_load_bank_sel <= active_bank_sel;
                        fmap_load_bank_sel   <= active_bank_sel;
                        fmap_store_bank_sel  <= active_bank_sel;
                        conv_stride_cfg      <= (scheduler_desc.stride == 4'd0) ? 4'd1 : scheduler_desc.stride;
                        weight_base_addr     <= DDR_WEIGHT_BASE_ADDR + scheduler_desc.weight_addr;
                        weight_param_addr    <= layer_param_addr(scheduler_desc);
                        weight_quant_enable  <= layer_has_exported_conv_quant(scheduler_desc);
                        weight_qmin          <= layer_quant_qmin(scheduler_desc);
                        weight_qmax          <= layer_quant_qmax(scheduler_desc);
                        weight_in_ch_cfg     <= clamp16(scheduler_desc.in_ch, MAX_IN_CH);
                        weight_out_ch_cfg    <= clamp16(scheduler_desc.out_ch, MAX_OUT_CH);
                        weight_kernel_cfg    <= (scheduler_desc.kernel == 4'd0) ? 4'd3 : scheduler_desc.kernel;
                        fmap_src_addr        <= DDR_FMAP_BASE_ADDR + scheduler_desc.src_addr;
                        fmap_src1_addr       <= DDR_FMAP_BASE_ADDR + scheduler_desc.src1_addr;
                        fmap_src2_addr       <= DDR_FMAP_BASE_ADDR + scheduler_desc.src2_addr;
                        fmap_dst_addr        <= DDR_FMAP_BASE_ADDR + scheduler_desc.dst_addr;
                        fmap_in_ch_cfg       <= clamp16((scheduler_desc.in_ch == 16'd0) ? scheduler_desc.out_ch : scheduler_desc.in_ch, MAX_IN_CH);
                        fmap_out_ch_cfg      <= clamp16((scheduler_desc.out_ch == 16'd0) ? scheduler_desc.in_ch : scheduler_desc.out_ch, MAX_OUT_CH);
                        fmap_num_inputs      <= (scheduler_desc.num_inputs == 2'd0) ? 2'd1 : scheduler_desc.num_inputs;
                        fmap_layer_id        <= scheduler_desc.layer_id;
                        fmap_output_shift    <= scheduler_desc.output_shift;
                        fmap_op_type         <= scheduler_desc.op_type;
                        fmap_bypass_store    <= !layer_uses_conv(scheduler_desc.op_type);
                        fmap_frame_stream_enable <= layer_uses_full_frame_stream(scheduler_desc);
                        fmap_conv_quant_enable <= layer_has_exported_conv_quant(scheduler_desc);
                        fmap_conv_qmin       <= layer_quant_qmin(scheduler_desc);
                        fmap_conv_qmax       <= layer_quant_qmax(scheduler_desc);
                        fmap_load_start      <= 1'b1;
                        state                <= HC_LOAD_FMAP;
                    end else if (scheduler_done) begin
                        accelerator_done <= 1'b1;
                    end
                end

                HC_LOAD_FMAP: begin
                    if (fmap_load_done) begin
                        if (layer_uses_conv(active_desc.op_type)) begin
                            weight_load_bank_sel <= active_bank_sel;
                            conv_stride_cfg      <= (active_desc.stride == 4'd0) ? 4'd1 : active_desc.stride;
                            weight_base_addr     <= DDR_WEIGHT_BASE_ADDR + active_desc.weight_addr;
                            weight_param_addr    <= layer_param_addr(active_desc);
                            weight_quant_enable  <= layer_has_exported_conv_quant(active_desc);
                            weight_qmin          <= layer_quant_qmin(active_desc);
                            weight_qmax          <= layer_quant_qmax(active_desc);
                            weight_in_ch_cfg     <= clamp16(active_desc.in_ch, MAX_IN_CH);
                            weight_out_ch_cfg    <= clamp16(active_desc.out_ch, MAX_OUT_CH);
                            weight_kernel_cfg    <= (active_desc.kernel == 4'd0) ? 4'd3 : active_desc.kernel;
                            weight_start         <= 1'b1;
                            state                <= HC_LOAD_WGT;
                        end else begin
                            fmap_store_bank_sel <= active_bank_sel;
                            fmap_dst_addr       <= DDR_FMAP_BASE_ADDR + active_desc.dst_addr;
                            fmap_out_ch_cfg     <= clamp16((active_desc.out_ch == 16'd0) ? active_desc.in_ch : active_desc.out_ch, MAX_OUT_CH);
                            fmap_store_start    <= 1'b1;
                            state               <= HC_STORE_FMAP;
                        end
                    end
                end

                HC_LOAD_WGT: begin
                    if (weight_done) begin
                        conv_start <= 1'b1;
                        state      <= HC_RUN_CONV;
                    end
                end

                HC_RUN_CONV: begin
                    if (conv_done) begin
                        fmap_store_bank_sel <= active_bank_sel;
                        fmap_dst_addr       <= DDR_FMAP_BASE_ADDR + active_desc.dst_addr;
                        fmap_out_ch_cfg     <= clamp16((active_desc.out_ch == 16'd0) ? active_desc.in_ch : active_desc.out_ch, MAX_OUT_CH);
                        fmap_layer_id       <= active_desc.layer_id;
                        fmap_store_start    <= 1'b1;
                        state               <= HC_STORE_FMAP;
                    end else if (prefetched_valid) begin
                        if (!prefetch_weight_done && !prefetch_weight_busy &&
                            layer_uses_conv(prefetched_desc.op_type)) begin
                            weight_load_bank_sel <= ~active_bank_sel;
                            conv_stride_cfg      <= (prefetched_desc.stride == 4'd0) ? 4'd1 : prefetched_desc.stride;
                            weight_base_addr     <= DDR_WEIGHT_BASE_ADDR + prefetched_desc.weight_addr;
                            weight_param_addr    <= layer_param_addr(prefetched_desc);
                            weight_quant_enable  <= layer_has_exported_conv_quant(prefetched_desc);
                            weight_qmin          <= layer_quant_qmin(prefetched_desc);
                            weight_qmax          <= layer_quant_qmax(prefetched_desc);
                            weight_in_ch_cfg     <= clamp16(prefetched_desc.in_ch, MAX_IN_CH);
                            weight_out_ch_cfg    <= clamp16(prefetched_desc.out_ch, MAX_OUT_CH);
                            weight_kernel_cfg    <= (prefetched_desc.kernel == 4'd0) ? 4'd3 : prefetched_desc.kernel;
                            weight_start         <= 1'b1;
                            prefetch_weight_busy <= 1'b1;
                        end

                        if (!prefetch_fmap_done &&
                            !prefetch_fmap_busy &&
                            !prefetch_fmap_deferred &&
                            !layer_uses_full_frame_stream(active_desc)) begin
                            fmap_load_bank_sel <= ~active_bank_sel;
                            fmap_src_addr      <= DDR_FMAP_BASE_ADDR + prefetched_desc.src_addr;
                            fmap_src1_addr     <= DDR_FMAP_BASE_ADDR + prefetched_desc.src1_addr;
                            fmap_src2_addr     <= DDR_FMAP_BASE_ADDR + prefetched_desc.src2_addr;
                            fmap_in_ch_cfg     <= clamp16((prefetched_desc.in_ch == 16'd0) ? prefetched_desc.out_ch : prefetched_desc.in_ch, MAX_IN_CH);
                            fmap_num_inputs    <= (prefetched_desc.num_inputs == 2'd0) ? 2'd1 : prefetched_desc.num_inputs;
                            fmap_layer_id      <= prefetched_desc.layer_id;
                            fmap_load_start    <= 1'b1;
                            prefetch_fmap_busy <= 1'b1;
                        end
                    end
                end

                HC_STORE_FMAP: begin
                    if (fmap_store_done) begin
                        scheduler_accept <= 1'b1;
                        state            <= HC_WAIT_READY;
                    end else if (prefetched_valid && !prefetch_weight_done &&
                                 !prefetch_weight_busy &&
                                 layer_uses_conv(prefetched_desc.op_type)) begin
                        weight_load_bank_sel <= ~active_bank_sel;
                        conv_stride_cfg      <= (prefetched_desc.stride == 4'd0) ? 4'd1 : prefetched_desc.stride;
                        weight_base_addr     <= DDR_WEIGHT_BASE_ADDR + prefetched_desc.weight_addr;
                        weight_param_addr    <= layer_param_addr(prefetched_desc);
                        weight_quant_enable  <= layer_has_exported_conv_quant(prefetched_desc);
                        weight_qmin          <= layer_quant_qmin(prefetched_desc);
                        weight_qmax          <= layer_quant_qmax(prefetched_desc);
                        weight_in_ch_cfg     <= clamp16(prefetched_desc.in_ch, MAX_IN_CH);
                        weight_out_ch_cfg    <= clamp16(prefetched_desc.out_ch, MAX_OUT_CH);
                        weight_kernel_cfg    <= (prefetched_desc.kernel == 4'd0) ? 4'd3 : prefetched_desc.kernel;
                        weight_start         <= 1'b1;
                        prefetch_weight_busy <= 1'b1;
                    end
                end

                HC_WAIT_READY: begin
                    if (prefetched_valid && prefetch_fmap_deferred &&
                        !prefetch_fmap_busy && !prefetch_fmap_done) begin
                        fmap_load_bank_sel   <= ~active_bank_sel;
                        fmap_src_addr        <= DDR_FMAP_BASE_ADDR + prefetched_desc.src_addr;
                        fmap_src1_addr       <= DDR_FMAP_BASE_ADDR + prefetched_desc.src1_addr;
                        fmap_src2_addr       <= DDR_FMAP_BASE_ADDR + prefetched_desc.src2_addr;
                        fmap_in_ch_cfg       <= clamp16((prefetched_desc.in_ch == 16'd0) ? prefetched_desc.out_ch : prefetched_desc.in_ch, MAX_IN_CH);
                        fmap_num_inputs      <= (prefetched_desc.num_inputs == 2'd0) ? 2'd1 : prefetched_desc.num_inputs;
                        fmap_layer_id        <= prefetched_desc.layer_id;
                        fmap_load_start      <= 1'b1;
                        prefetch_fmap_busy   <= 1'b1;
                        prefetch_fmap_deferred <= 1'b0;
                    end else if (prefetched_valid && !prefetch_weight_done &&
                                 !prefetch_weight_busy &&
                                 layer_uses_conv(prefetched_desc.op_type)) begin
                        weight_load_bank_sel <= ~active_bank_sel;
                        conv_stride_cfg      <= (prefetched_desc.stride == 4'd0) ? 4'd1 : prefetched_desc.stride;
                        weight_base_addr     <= DDR_WEIGHT_BASE_ADDR + prefetched_desc.weight_addr;
                        weight_param_addr    <= layer_param_addr(prefetched_desc);
                        weight_quant_enable  <= layer_has_exported_conv_quant(prefetched_desc);
                        weight_qmin          <= layer_quant_qmin(prefetched_desc);
                        weight_qmax          <= layer_quant_qmax(prefetched_desc);
                        weight_in_ch_cfg     <= clamp16(prefetched_desc.in_ch, MAX_IN_CH);
                        weight_out_ch_cfg    <= clamp16(prefetched_desc.out_ch, MAX_OUT_CH);
                        weight_kernel_cfg    <= (prefetched_desc.kernel == 4'd0) ? 4'd3 : prefetched_desc.kernel;
                        weight_start         <= 1'b1;
                        prefetch_weight_busy <= 1'b1;
                    end else if (prefetched_valid && !prefetch_fmap_done &&
                                 !prefetch_fmap_busy && !prefetch_fmap_deferred) begin
                        fmap_load_bank_sel <= ~active_bank_sel;
                        fmap_src_addr      <= DDR_FMAP_BASE_ADDR + prefetched_desc.src_addr;
                        fmap_src1_addr     <= DDR_FMAP_BASE_ADDR + prefetched_desc.src1_addr;
                        fmap_src2_addr     <= DDR_FMAP_BASE_ADDR + prefetched_desc.src2_addr;
                        fmap_in_ch_cfg     <= clamp16((prefetched_desc.in_ch == 16'd0) ? prefetched_desc.out_ch : prefetched_desc.in_ch, MAX_IN_CH);
                        fmap_num_inputs    <= (prefetched_desc.num_inputs == 2'd0) ? 2'd1 : prefetched_desc.num_inputs;
                        fmap_layer_id      <= prefetched_desc.layer_id;
                        fmap_load_start    <= 1'b1;
                        prefetch_fmap_busy <= 1'b1;
                    end else if (prefetched_valid && prefetch_fmap_done && prefetch_weight_done) begin
                        active_desc          <= prefetched_desc;
                        active_bank_sel      <= ~active_bank_sel;
                        fmap_store_bank_sel  <= ~active_bank_sel;
                        fmap_layer_id        <= prefetched_desc.layer_id;
                        fmap_output_shift    <= prefetched_desc.output_shift;
                        fmap_op_type         <= prefetched_desc.op_type;
                        fmap_bypass_store    <= !layer_uses_conv(prefetched_desc.op_type);
                        fmap_conv_quant_enable <= layer_has_exported_conv_quant(prefetched_desc);
                        fmap_conv_qmin       <= layer_quant_qmin(prefetched_desc);
                        fmap_conv_qmax       <= layer_quant_qmax(prefetched_desc);
                        fmap_src_addr        <= DDR_FMAP_BASE_ADDR + prefetched_desc.src_addr;
                        fmap_src1_addr       <= DDR_FMAP_BASE_ADDR + prefetched_desc.src1_addr;
                        fmap_src2_addr       <= DDR_FMAP_BASE_ADDR + prefetched_desc.src2_addr;
                        fmap_dst_addr        <= DDR_FMAP_BASE_ADDR + prefetched_desc.dst_addr;
                        conv_stride_cfg      <= (prefetched_desc.stride == 4'd0) ? 4'd1 : prefetched_desc.stride;
                        fmap_out_ch_cfg      <= clamp16((prefetched_desc.out_ch == 16'd0) ? prefetched_desc.in_ch : prefetched_desc.out_ch, MAX_OUT_CH);
                        fmap_num_inputs      <= (prefetched_desc.num_inputs == 2'd0) ? 2'd1 : prefetched_desc.num_inputs;
                        prefetched_valid     <= 1'b0;
                        prefetch_weight_busy <= 1'b0;
                        prefetch_weight_done <= 1'b0;
                        prefetch_fmap_busy   <= 1'b0;
                        prefetch_fmap_done   <= 1'b0;
                        prefetch_fmap_deferred <= 1'b0;
                        if (layer_uses_conv(prefetched_desc.op_type)) begin
                            conv_start <= 1'b1;
                            state      <= HC_RUN_CONV;
                        end else begin
                            fmap_store_start <= 1'b1;
                            state            <= HC_STORE_FMAP;
                        end
                    end else if (!prefetched_valid && scheduler_done) begin
                        accelerator_done <= 1'b1;
                        state            <= HC_IDLE;
                    end
                end
            endcase
        end
    end
endmodule
