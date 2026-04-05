module feature_map_pool #(
    parameter ADDR_W = 32,
    parameter DATA_W = 512,
    parameter IMG_W = 16,
    parameter IMG_H = 16,
    parameter MAX_IN_CH = 64,
    parameter MAX_OUT_CH = 64
)(
    input  wire clk,
    input  wire rst_n,
    input  wire load_start,
    input  wire load_bank_sel,
    input  wire store_start,
    input  wire store_bank_sel,
    input  wire conv_start,
    input  wire active_bank_sel,
    input  wire [ADDR_W-1:0] src_addr,
    input  wire [ADDR_W-1:0] src1_addr,
    input  wire [ADDR_W-1:0] src2_addr,
    input  wire [ADDR_W-1:0] dst_addr,
    input  wire [15:0] in_ch_cfg,
    input  wire [15:0] out_ch_cfg,
    input  wire [1:0]  num_inputs,
    input  wire [7:0]  layer_id,
    input  wire [7:0] output_shift,
    input  wire [2:0] op_type,
    input  wire bypass_store,
    input  wire frame_stream_enable,
    input  wire conv_quant_enable,
    input  wire signed [7:0] conv_qmin,
    input  wire signed [7:0] conv_qmax,
    output reg  load_busy,
    output reg  load_done,
    output reg  store_busy,
    output reg  store_done,
    output reg  rd_cmd_valid,
    input  wire rd_cmd_ready,
    output reg  [ADDR_W-1:0] rd_cmd_addr,
    output reg  [15:0] rd_cmd_beats,
    input  wire rd_data_valid,
    output wire rd_data_ready,
    input  wire [DATA_W-1:0] rd_data,
    input  wire rd_data_last,
    output reg  wr_cmd_valid,
    input  wire wr_cmd_ready,
    output reg  [ADDR_W-1:0] wr_cmd_addr,
    output reg  [15:0] wr_cmd_beats,
    output reg  [DATA_W-1:0] wr_data,
    output reg  [DATA_W/8-1:0] wr_strb,
    output reg  wr_data_valid,
    input  wire wr_data_ready,
    output reg  wr_data_last,
    input  wire wr_done,
    output reg signed [7:0] image_tile [0:MAX_IN_CH-1][0:IMG_H-1][0:IMG_W-1],
    input  wire conv_valid,
    input  wire [15:0] conv_x,
    input  wire [15:0] conv_y,
    input  wire signed [31:0] conv_out [0:MAX_OUT_CH-1],
    input  wire signed [31:0] conv_bias [0:MAX_OUT_CH-1],
    input  wire signed [15:0] conv_requant_m [0:MAX_OUT_CH-1],
    input  wire signed [7:0] conv_requant_n [0:MAX_OUT_CH-1],
    output reg  frame_pixel_valid,
    input  wire frame_pixel_ready,
    output reg  [7:0] frame_pixel_in [0:2]
);
    import yolo_fpga_pkg::*;

    localparam int DATA_BYTES = DATA_W / 8;
    localparam int INPUT_BYTES_MAX = MAX_IN_CH * IMG_W * IMG_H;
    localparam int OUTPUT_BYTES_MAX = MAX_OUT_CH * IMG_W * IMG_H;
    localparam int STREAM_FRAME_W = 640;
    localparam int STREAM_FRAME_H = 640;
    localparam int STREAM_IN_CH = 3;
    localparam int STREAM_OUT_CH = 32;
    localparam int STREAM_KERNEL = 6;
    localparam int STREAM_STRIDE = 2;
    localparam int STREAM_PAD = 2;
    localparam int STREAM_OUT_W = ((STREAM_FRAME_W + (2 * STREAM_PAD) - STREAM_KERNEL) / STREAM_STRIDE) + 1;
    localparam int STREAM_OUT_H = ((STREAM_FRAME_H + (2 * STREAM_PAD) - STREAM_KERNEL) / STREAM_STRIDE) + 1;
    localparam int STREAM_ROW_BEATS = (STREAM_FRAME_W + DATA_BYTES - 1) / DATA_BYTES;
    localparam int STREAM_TOTAL_OUT_BYTES = STREAM_OUT_W * STREAM_OUT_H * STREAM_OUT_CH;
    localparam int STREAM_TOTAL_OUT_BEATS = (STREAM_TOTAL_OUT_BYTES + DATA_BYTES - 1) / DATA_BYTES;
    localparam int STREAM_BURST_MAX_BEATS = 256;
    localparam int FRAME_WRITE_FIFO_DEPTH = 64;

    reg signed [7:0] image_tile_bank0 [0:MAX_IN_CH-1][0:IMG_H-1][0:IMG_W-1];
    reg signed [7:0] image_tile_bank1 [0:MAX_IN_CH-1][0:IMG_H-1][0:IMG_W-1];
    reg signed [7:0] output_tile [0:MAX_OUT_CH-1][0:IMG_H-1][0:IMG_W-1];

    integer c;
    integer y;
    integer x;
    integer lane;
    integer flat_idx;
    integer local_ch_idx;
    integer ch_idx;
    integer y_idx;
    integer x_idx;
    integer src_y_idx;
    integer src_x_idx;
    integer fifo_idx;
    integer total_input_bytes;
    integer total_output_bytes;
    integer input_bytes_loaded;
    integer output_bytes_packed;
    integer active_in_ch_q;
    integer active_out_ch_q;
    integer active_loaded_ch_q;
    integer load_phase_q;
    integer load_phase_count_q;
    integer load_phase_channels_q;
    integer load_phase_channel_base_q;
    reg [ADDR_W-1:0] src_addr_q;
    reg [ADDR_W-1:0] src1_addr_q;
    reg [ADDR_W-1:0] src2_addr_q;
    reg [1:0] num_inputs_q;
    reg [7:0] layer_id_q;
    reg [2:0] op_type_q;
    reg load_bank_sel_q;
    reg store_bank_sel_q;
    reg frame_stream_mode_q;
    reg frame_stream_armed_q;
    reg frame_conv_started_q;
    reg frame_conv_done_q;
    reg frame_store_wait_q;
    reg frame_rd_active_q;
    reg frame_emit_active_q;
    integer frame_rd_row_q;
    integer frame_rd_ch_q;
    integer frame_rd_bytes_loaded_q;
    integer frame_emit_x_q;
    integer frame_wr_resp_count_q;
    reg [7:0] frame_row_buf [0:STREAM_IN_CH-1][0:STREAM_FRAME_W-1];
    reg [255:0] frame_half_word_q;
    reg frame_half_full_q;
    reg [DATA_W-1:0] frame_pending_word_q;
    reg frame_pending_valid_q;
    reg [DATA_W-1:0] frame_word_fifo [0:FRAME_WRITE_FIFO_DEPTH-1];
    integer frame_word_fifo_count_q;
    integer frame_word_fifo_wr_idx_q;
    integer frame_word_fifo_rd_idx_q;
    integer frame_wr_addr_q;
    integer frame_wr_beats_remaining_q;
    integer frame_wr_burst_beats_q;
    integer frame_wr_burst_beats_sent_q;
    reg frame_wr_wait_resp_q;
    reg frame_wr_cmd_open_q;
    reg frame_writer_overflow_q;
    wire frame_word_push;
    wire frame_word_pop;

    function automatic integer clamp_positive(
        input [15:0] value,
        input integer limit
    );
        begin
            if (value == 16'd0) begin
                clamp_positive = 1;
            end else if (value > limit[15:0]) begin
                clamp_positive = limit;
            end else begin
                clamp_positive = value;
            end
        end
    endfunction

    function automatic integer resolve_num_inputs(
        input [1:0] value
    );
        begin
            if (value == 2'd0) begin
                resolve_num_inputs = 1;
            end else begin
                resolve_num_inputs = value;
            end
        end
    endfunction

    function automatic integer phase_channel_count(
        input [2:0] op_type_f,
        input integer phase_idx,
        input integer phase_count,
        input integer active_in_ch_f,
        input integer active_out_ch_f
    );
        integer base_ch;
        integer rem_ch;
        begin
            case (op_type_f)
                OP_CONCAT: begin
                    if (phase_count <= 0) begin
                        phase_channel_count = active_out_ch_f;
                    end else begin
                        base_ch = active_out_ch_f / phase_count;
                        rem_ch  = active_out_ch_f % phase_count;
                        phase_channel_count = base_ch;
                        if (phase_idx < rem_ch) begin
                            phase_channel_count = phase_channel_count + 1;
                        end
                    end
                end
                OP_ADD: begin
                    phase_channel_count = active_out_ch_f;
                end
                default: begin
                    phase_channel_count = active_in_ch_f;
                end
            endcase

            if (phase_channel_count < 1) begin
                phase_channel_count = 1;
            end
        end
    endfunction

    function automatic integer phase_channel_base(
        input [2:0] op_type_f,
        input integer phase_idx,
        input integer phase_count,
        input integer active_in_ch_f,
        input integer active_out_ch_f
    );
        integer idx;
        begin
            phase_channel_base = 0;
            if (op_type_f == OP_CONCAT) begin
                for (idx = 0; idx < phase_idx; idx = idx + 1) begin
                    phase_channel_base = phase_channel_base +
                        phase_channel_count(op_type_f, idx, phase_count, active_in_ch_f, active_out_ch_f);
                end
            end
        end
    endfunction

    function automatic [ADDR_W-1:0] phase_addr(
        input integer phase_idx,
        input [ADDR_W-1:0] src0_f,
        input [ADDR_W-1:0] src1_f,
        input [ADDR_W-1:0] src2_f
    );
        begin
            case (phase_idx)
                0: phase_addr = src0_f;
                1: phase_addr = src1_f;
                default: phase_addr = src2_f;
            endcase
        end
    endfunction

    function automatic integer result_channel_count(
        input [2:0] op_type_f,
        input integer active_in_ch_f,
        input integer active_out_ch_f
    );
        begin
            case (op_type_f)
                OP_CONCAT,
                OP_ADD: result_channel_count = active_out_ch_f;
                default: result_channel_count = active_in_ch_f;
            endcase

            if (result_channel_count < 1) begin
                result_channel_count = 1;
            end
        end
    endfunction

    function automatic logic signed [7:0] sat_add_i8(
        input logic signed [7:0] a,
        input logic signed [7:0] b
    );
        logic signed [8:0] sum;
        begin
            sum = a + b;
            if (sum > 9'sd127) begin
                sat_add_i8 = 8'sd127;
            end else if (sum < -9'sd128) begin
                sat_add_i8 = -8'sd128;
            end else begin
                sat_add_i8 = sum[7:0];
            end
        end
    endfunction

    function automatic logic signed [63:0] rsr_i64(
        input logic signed [63:0] value,
        input integer shift_bits
    );
        logic signed [63:0] offset;
        logic signed [63:0] sign_term;
        begin
            if (shift_bits <= 0) begin
                rsr_i64 = value;
            end else begin
                offset = 64'sd1 <<< (shift_bits - 1);
                if (value < 0) begin
                    sign_term = -64'sd1;
                end else begin
                    sign_term = 64'sd0;
                end
                rsr_i64 = (value + (offset - sign_term)) >>> shift_bits;
            end
        end
    endfunction

    function automatic logic signed [7:0] apply_conv_quant(
        input logic signed [31:0] acc_value_f,
        input logic signed [31:0] bias_value_f,
        input logic signed [15:0] requant_m_f,
        input logic signed [7:0] requant_n_f,
        input logic conv_quant_enable_f,
        input logic signed [7:0] conv_qmin_f,
        input logic signed [7:0] conv_qmax_f,
        input logic [7:0] output_shift_f
    );
        logic signed [63:0] accum_with_bias;
        logic signed [63:0] mul_value;
        logic signed [63:0] quantized_value;
        integer shift_bits;
        integer qmin_i;
        integer qmax_i;
        begin
            if (!conv_quant_enable_f) begin
                apply_conv_quant = sat_shift_to_i8(acc_value_f, output_shift_f);
            end else begin
                accum_with_bias = acc_value_f + bias_value_f;
                mul_value = accum_with_bias * requant_m_f;
                if (requant_n_f < 0) begin
                    shift_bits = -requant_n_f;
                    quantized_value = rsr_i64(mul_value, shift_bits);
                end else if (requant_n_f > 0) begin
                    quantized_value = mul_value <<< requant_n_f;
                end else begin
                    quantized_value = mul_value;
                end

                qmin_i = conv_qmin_f;
                qmax_i = conv_qmax_f;
                if (quantized_value > qmax_i) begin
                    apply_conv_quant = conv_qmax_f;
                end else if (quantized_value < qmin_i) begin
                    apply_conv_quant = conv_qmin_f;
                end else begin
                    apply_conv_quant = quantized_value[7:0];
                end
            end
        end
    endfunction

    function automatic logic [7:0] act_lut_u8(
        input [7:0] layer_id_f,
        input logic signed [7:0] preact_value_f
    );
        begin
`ifdef USE_EXPANDED_EXPORTED_LAYER_ROM
`include "export/yolov5s-voc-mpq/expanded_act_lut.svh"
`else
            if (preact_value_f < 0) begin
                act_lut_u8 = 8'd0;
            end else begin
                act_lut_u8 = preact_value_f[7:0];
            end
`endif
        end
    endfunction

    function automatic logic [7:0] apply_bypass_op(
        input logic signed [7:0] value,
        input [2:0] op_type_f,
        input [7:0] layer_id_f
    );
        begin
            case (op_type_f)
                OP_ACT:  apply_bypass_op = act_lut_u8(layer_id_f, value);
                default: apply_bypass_op = value[7:0];
            endcase
        end
    endfunction

    function automatic logic signed [7:0] decode_input_i8(
        input [7:0] layer_id_f,
        input [7:0] raw_value_f
    );
        integer decoded_int;
        begin
`ifdef USE_EXPANDED_EXPORTED_LAYER_ROM
`include "export/yolov5s-voc-mpq/expanded_input_decode.svh"
`else
            decode_input_i8 = $signed(raw_value_f);
`endif
        end
    endfunction

    function automatic integer stream_row_addr(
        input [ADDR_W-1:0] base_addr_f,
        input integer channel_idx_f,
        input integer row_idx_f
    );
        begin
            stream_row_addr =
                base_addr_f +
                (channel_idx_f * STREAM_FRAME_W * STREAM_FRAME_H) +
                (row_idx_f * STREAM_FRAME_W);
        end
    endfunction

    function automatic integer limited_stream_burst(
        input integer beats_f
    );
        begin
            if (beats_f > STREAM_BURST_MAX_BEATS) begin
                limited_stream_burst = STREAM_BURST_MAX_BEATS;
            end else begin
                limited_stream_burst = beats_f;
            end
        end
    endfunction

    assign rd_data_ready = 1'b1;
    assign frame_word_push = frame_stream_mode_q && conv_valid && frame_half_full_q;
    assign frame_word_pop = frame_stream_mode_q && frame_wr_cmd_open_q &&
                            (frame_word_fifo_count_q > 0) && !wr_data_valid;

    always @* begin
        frame_pixel_valid = 1'b0;
        frame_pixel_in[0] = 8'd0;
        frame_pixel_in[1] = 8'd0;
        frame_pixel_in[2] = 8'd0;
        if (frame_stream_mode_q && frame_emit_active_q) begin
            frame_pixel_valid = 1'b1;
            frame_pixel_in[0] = frame_row_buf[0][frame_emit_x_q];
            frame_pixel_in[1] = frame_row_buf[1][frame_emit_x_q];
            frame_pixel_in[2] = frame_row_buf[2][frame_emit_x_q];
        end
    end

    always @* begin
        for (c = 0; c < MAX_IN_CH; c = c + 1) begin
            for (y = 0; y < IMG_H; y = y + 1) begin
                for (x = 0; x < IMG_W; x = x + 1) begin
                    if (active_bank_sel) begin
                        image_tile[c][y][x] = image_tile_bank1[c][y][x];
                    end else begin
                        image_tile[c][y][x] = image_tile_bank0[c][y][x];
                    end
                end
            end
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            load_busy               <= 1'b0;
            load_done               <= 1'b0;
            store_busy              <= 1'b0;
            store_done              <= 1'b0;
            rd_cmd_valid            <= 1'b0;
            rd_cmd_addr             <= '0;
            rd_cmd_beats            <= '0;
            wr_cmd_valid            <= 1'b0;
            wr_cmd_addr             <= '0;
            wr_cmd_beats            <= '0;
            wr_data                 <= '0;
            wr_strb                 <= '0;
            wr_data_valid           <= 1'b0;
            wr_data_last            <= 1'b0;
            total_input_bytes       <= 0;
            total_output_bytes      <= 0;
            input_bytes_loaded      <= 0;
            output_bytes_packed     <= 0;
            active_in_ch_q          <= 1;
            active_out_ch_q         <= 1;
            active_loaded_ch_q      <= 1;
            load_phase_q            <= 0;
            load_phase_count_q      <= 1;
            load_phase_channels_q   <= 1;
            load_phase_channel_base_q <= 0;
            src_addr_q              <= '0;
            src1_addr_q             <= '0;
            src2_addr_q             <= '0;
            num_inputs_q            <= 2'd1;
            layer_id_q              <= '0;
            op_type_q               <= OP_CONV;
            load_bank_sel_q         <= 1'b0;
            store_bank_sel_q        <= 1'b0;
            frame_stream_mode_q     <= 1'b0;
            frame_stream_armed_q    <= 1'b0;
            frame_conv_started_q    <= 1'b0;
            frame_conv_done_q       <= 1'b0;
            frame_store_wait_q      <= 1'b0;
            frame_rd_active_q       <= 1'b0;
            frame_emit_active_q     <= 1'b0;
            frame_rd_row_q          <= 0;
            frame_rd_ch_q           <= 0;
            frame_rd_bytes_loaded_q <= 0;
            frame_emit_x_q          <= 0;
            frame_half_word_q       <= '0;
            frame_half_full_q       <= 1'b0;
            frame_pending_word_q    <= '0;
            frame_pending_valid_q   <= 1'b0;
            frame_word_fifo_count_q <= 0;
            frame_word_fifo_wr_idx_q <= 0;
            frame_word_fifo_rd_idx_q <= 0;
            frame_wr_addr_q         <= 0;
            frame_wr_beats_remaining_q <= 0;
            frame_wr_burst_beats_q  <= 0;
            frame_wr_burst_beats_sent_q <= 0;
            frame_wr_wait_resp_q    <= 1'b0;
            frame_wr_cmd_open_q     <= 1'b0;
            frame_writer_overflow_q <= 1'b0;
            frame_wr_resp_count_q   <= 0;
            for (c = 0; c < MAX_IN_CH; c = c + 1) begin
                for (y = 0; y < IMG_H; y = y + 1) begin
                    for (x = 0; x < IMG_W; x = x + 1) begin
                        image_tile_bank0[c][y][x] <= 8'sd0;
                        image_tile_bank1[c][y][x] <= 8'sd0;
                    end
                end
            end
            for (c = 0; c < STREAM_IN_CH; c = c + 1) begin
                for (x = 0; x < STREAM_FRAME_W; x = x + 1) begin
                    frame_row_buf[c][x] <= 8'd0;
                end
            end
            for (fifo_idx = 0; fifo_idx < FRAME_WRITE_FIFO_DEPTH; fifo_idx = fifo_idx + 1) begin
                frame_word_fifo[fifo_idx] <= '0;
            end
            for (c = 0; c < MAX_OUT_CH; c = c + 1) begin
                for (y = 0; y < IMG_H; y = y + 1) begin
                    for (x = 0; x < IMG_W; x = x + 1) begin
                        output_tile[c][y][x] <= 8'sd0;
                    end
                end
            end
        end else begin
            load_done  <= 1'b0;
            store_done <= 1'b0;

            if (load_start && !load_busy && frame_stream_enable) begin
                $display("[%0t] INFO: feature_map_pool frame-stream load_start layer=%0d src=0x%08h dst=0x%08h",
                         $realtime, layer_id, src_addr, dst_addr);
                active_in_ch_q      <= STREAM_IN_CH;
                active_out_ch_q     <= STREAM_OUT_CH;
                active_loaded_ch_q  <= STREAM_IN_CH;
                load_busy           <= 1'b0;
                load_done           <= 1'b1;
                input_bytes_loaded  <= 0;
                src_addr_q          <= src_addr;
                src1_addr_q         <= src1_addr;
                src2_addr_q         <= src2_addr;
                num_inputs_q        <= 2'd1;
                layer_id_q          <= layer_id;
                op_type_q           <= op_type;
                load_bank_sel_q     <= load_bank_sel;
                store_bank_sel_q    <= store_bank_sel;
                frame_stream_mode_q <= 1'b1;
                frame_stream_armed_q <= 1'b1;
                frame_conv_started_q <= 1'b0;
                frame_conv_done_q   <= 1'b0;
                frame_store_wait_q  <= 1'b0;
                frame_rd_active_q   <= 1'b0;
                frame_emit_active_q <= 1'b0;
                frame_rd_row_q      <= 0;
                frame_rd_ch_q       <= 0;
                frame_rd_bytes_loaded_q <= 0;
                frame_emit_x_q      <= 0;
                frame_half_word_q   <= '0;
                frame_half_full_q   <= 1'b0;
                frame_pending_word_q <= '0;
                frame_pending_valid_q <= 1'b0;
                frame_word_fifo_count_q <= 0;
                frame_word_fifo_wr_idx_q <= 0;
                frame_word_fifo_rd_idx_q <= 0;
                frame_wr_addr_q     <= dst_addr;
                frame_wr_beats_remaining_q <= STREAM_TOTAL_OUT_BEATS;
                frame_wr_burst_beats_q <= 0;
                frame_wr_burst_beats_sent_q <= 0;
                frame_wr_wait_resp_q <= 1'b0;
                frame_wr_cmd_open_q <= 1'b0;
                frame_writer_overflow_q <= 1'b0;
                frame_wr_resp_count_q <= 0;
                rd_cmd_valid        <= 1'b0;
                wr_cmd_valid        <= 1'b0;
                wr_data_valid       <= 1'b0;
                wr_data_last        <= 1'b0;
            end else if (load_start && !load_busy) begin
                $display("[%0t] INFO: feature_map_pool tile load_start layer=%0d src=0x%08h dst=0x%08h in_ch=%0d out_ch=%0d",
                         $realtime, layer_id, src_addr, dst_addr, in_ch_cfg, out_ch_cfg);
                active_in_ch_q      <= clamp_positive(in_ch_cfg, MAX_IN_CH);
                active_out_ch_q     <= clamp_positive(out_ch_cfg, MAX_OUT_CH);
                active_loaded_ch_q  <= result_channel_count(
                    op_type,
                    clamp_positive(in_ch_cfg, MAX_IN_CH),
                    clamp_positive(out_ch_cfg, MAX_OUT_CH)
                );
                load_busy           <= 1'b1;
                input_bytes_loaded  <= 0;
                src_addr_q          <= src_addr;
                src1_addr_q         <= src1_addr;
                src2_addr_q         <= src2_addr;
                num_inputs_q        <= num_inputs;
                layer_id_q          <= layer_id;
                op_type_q           <= op_type;
                load_bank_sel_q     <= load_bank_sel;
                frame_stream_mode_q <= 1'b0;
                frame_stream_armed_q <= 1'b0;
                load_phase_q        <= 0;
                load_phase_count_q  <= resolve_num_inputs(num_inputs);
                load_phase_channels_q <= phase_channel_count(
                    op_type,
                    0,
                    resolve_num_inputs(num_inputs),
                    clamp_positive(in_ch_cfg, MAX_IN_CH),
                    clamp_positive(out_ch_cfg, MAX_OUT_CH)
                );
                load_phase_channel_base_q <= 0;
                total_input_bytes <= phase_channel_count(
                    op_type,
                    0,
                    resolve_num_inputs(num_inputs),
                    clamp_positive(in_ch_cfg, MAX_IN_CH),
                    clamp_positive(out_ch_cfg, MAX_OUT_CH)
                ) * IMG_W * IMG_H;
                rd_cmd_addr  <= src_addr;
                rd_cmd_beats <= ((phase_channel_count(
                    op_type,
                    0,
                    resolve_num_inputs(num_inputs),
                    clamp_positive(in_ch_cfg, MAX_IN_CH),
                    clamp_positive(out_ch_cfg, MAX_OUT_CH)
                ) * IMG_W * IMG_H) + DATA_BYTES - 1) / DATA_BYTES;
                rd_cmd_valid <= 1'b1;

                for (c = 0; c < MAX_IN_CH; c = c + 1) begin
                    for (y = 0; y < IMG_H; y = y + 1) begin
                        for (x = 0; x < IMG_W; x = x + 1) begin
                            if (load_bank_sel) begin
                                image_tile_bank1[c][y][x] <= 8'sd0;
                            end else begin
                                image_tile_bank0[c][y][x] <= 8'sd0;
                            end
                        end
                    end
                end

                if (load_bank_sel == active_bank_sel) begin
                    for (c = 0; c < MAX_OUT_CH; c = c + 1) begin
                        for (y = 0; y < IMG_H; y = y + 1) begin
                            for (x = 0; x < IMG_W; x = x + 1) begin
                                output_tile[c][y][x] <= 8'sd0;
                            end
                        end
                    end
                end
            end

            if (rd_cmd_valid && rd_cmd_ready) begin
                rd_cmd_valid <= 1'b0;
            end

            if (frame_rd_active_q && rd_data_valid) begin
                for (lane = 0; lane < DATA_BYTES; lane = lane + 1) begin
                    flat_idx = frame_rd_bytes_loaded_q + lane;
                    if (flat_idx < STREAM_FRAME_W) begin
                        frame_row_buf[frame_rd_ch_q][flat_idx] <= rd_data[lane*8 +: 8];
                    end
                end

                frame_rd_bytes_loaded_q <= frame_rd_bytes_loaded_q + DATA_BYTES;

                if (rd_data_last || (frame_rd_bytes_loaded_q + DATA_BYTES >= STREAM_FRAME_W)) begin
                    if (frame_rd_ch_q < (STREAM_IN_CH - 1)) begin
                        frame_rd_ch_q <= frame_rd_ch_q + 1;
                        frame_rd_bytes_loaded_q <= 0;
                        rd_cmd_addr <= stream_row_addr(
                            src_addr_q,
                            frame_rd_ch_q + 1,
                            frame_rd_row_q
                        );
                        rd_cmd_beats <= STREAM_ROW_BEATS;
                        rd_cmd_valid <= 1'b1;
                    end else begin
                        frame_rd_active_q <= 1'b0;
                        frame_emit_active_q <= 1'b1;
                        frame_rd_ch_q <= 0;
                        frame_rd_bytes_loaded_q <= 0;
                        frame_emit_x_q <= 0;
                    end
                end
            end else if (load_busy && rd_data_valid) begin
                for (lane = 0; lane < DATA_BYTES; lane = lane + 1) begin
                    flat_idx = input_bytes_loaded + lane;
                    if ((flat_idx < total_input_bytes) && (flat_idx < INPUT_BYTES_MAX)) begin
                        local_ch_idx = flat_idx / (IMG_W * IMG_H);
                        ch_idx = load_phase_channel_base_q + local_ch_idx;
                        y_idx  = (flat_idx % (IMG_W * IMG_H)) / IMG_W;
                        x_idx  = flat_idx % IMG_W;

                        if (ch_idx < MAX_IN_CH) begin
                            if (load_bank_sel_q) begin
                                if ((op_type_q == OP_ADD) && (load_phase_q > 0)) begin
                                    image_tile_bank1[ch_idx][y_idx][x_idx] <= sat_add_i8(
                                        image_tile_bank1[ch_idx][y_idx][x_idx],
                                        decode_input_i8(layer_id_q, rd_data[lane*8 +: 8])
                                    );
                                end else begin
                                    image_tile_bank1[ch_idx][y_idx][x_idx] <= decode_input_i8(layer_id_q, rd_data[lane*8 +: 8]);
                                end
                            end else begin
                                if ((op_type_q == OP_ADD) && (load_phase_q > 0)) begin
                                    image_tile_bank0[ch_idx][y_idx][x_idx] <= sat_add_i8(
                                        image_tile_bank0[ch_idx][y_idx][x_idx],
                                        decode_input_i8(layer_id_q, rd_data[lane*8 +: 8])
                                    );
                                end else begin
                                    image_tile_bank0[ch_idx][y_idx][x_idx] <= decode_input_i8(layer_id_q, rd_data[lane*8 +: 8]);
                                end
                            end
                        end
                    end
                end

                input_bytes_loaded <= input_bytes_loaded + DATA_BYTES;

                if (rd_data_last || (input_bytes_loaded + DATA_BYTES >= total_input_bytes)) begin
                    if ((load_phase_q + 1) < load_phase_count_q) begin
                        load_phase_q <= load_phase_q + 1;
                        load_phase_channels_q <= phase_channel_count(
                            op_type_q,
                            load_phase_q + 1,
                            load_phase_count_q,
                            active_in_ch_q,
                            active_out_ch_q
                        );
                        load_phase_channel_base_q <= phase_channel_base(
                            op_type_q,
                            load_phase_q + 1,
                            load_phase_count_q,
                            active_in_ch_q,
                            active_out_ch_q
                        );
                        total_input_bytes <= phase_channel_count(
                            op_type_q,
                            load_phase_q + 1,
                            load_phase_count_q,
                            active_in_ch_q,
                            active_out_ch_q
                        ) * IMG_W * IMG_H;
                        input_bytes_loaded <= 0;
                        rd_cmd_addr <= phase_addr(
                            load_phase_q + 1,
                            src_addr_q,
                            src1_addr_q,
                            src2_addr_q
                        );
                        rd_cmd_beats <= ((phase_channel_count(
                            op_type_q,
                            load_phase_q + 1,
                            load_phase_count_q,
                            active_in_ch_q,
                            active_out_ch_q
                        ) * IMG_W * IMG_H) + DATA_BYTES - 1) / DATA_BYTES;
                        rd_cmd_valid <= 1'b1;
                    end else begin
                        load_busy <= 1'b0;
                        load_done <= 1'b1;
                    end
                end
            end

            if (frame_emit_active_q && frame_pixel_ready) begin
                if (frame_emit_x_q == (STREAM_FRAME_W - 1)) begin
                    frame_emit_active_q <= 1'b0;
                    frame_emit_x_q <= 0;
                    if (frame_rd_row_q < (STREAM_FRAME_H - 1)) begin
                        frame_rd_row_q <= frame_rd_row_q + 1;
                        frame_rd_ch_q <= 0;
                        frame_rd_bytes_loaded_q <= 0;
                        frame_rd_active_q <= 1'b1;
                        rd_cmd_addr <= stream_row_addr(src_addr_q, 0, frame_rd_row_q + 1);
                        rd_cmd_beats <= STREAM_ROW_BEATS;
                        rd_cmd_valid <= 1'b1;
                    end
                end else begin
                    frame_emit_x_q <= frame_emit_x_q + 1;
                end
            end

            if (conv_start && frame_stream_mode_q) begin
                frame_conv_started_q <= 1'b1;
                frame_conv_done_q <= 1'b0;
                frame_store_wait_q <= 1'b0;
                frame_rd_row_q <= 0;
                frame_rd_ch_q <= 0;
                frame_rd_bytes_loaded_q <= 0;
                frame_emit_active_q <= 1'b0;
                frame_emit_x_q <= 0;
                frame_rd_active_q <= 1'b1;
                frame_half_word_q <= '0;
                frame_half_full_q <= 1'b0;
                frame_pending_word_q <= '0;
                frame_pending_valid_q <= 1'b0;
                frame_word_fifo_count_q <= 0;
                frame_word_fifo_wr_idx_q <= 0;
                frame_word_fifo_rd_idx_q <= 0;
                frame_wr_addr_q <= dst_addr;
                frame_wr_beats_remaining_q <= STREAM_TOTAL_OUT_BEATS;
                frame_wr_burst_beats_q <= limited_stream_burst(STREAM_TOTAL_OUT_BEATS);
                frame_wr_burst_beats_sent_q <= 0;
                frame_wr_wait_resp_q <= 1'b0;
                frame_wr_cmd_open_q <= 1'b0;
                frame_writer_overflow_q <= 1'b0;
                rd_cmd_addr <= stream_row_addr(src_addr_q, 0, 0);
                rd_cmd_beats <= STREAM_ROW_BEATS;
                rd_cmd_valid <= 1'b1;
                wr_cmd_addr <= dst_addr;
                wr_cmd_beats <= limited_stream_burst(STREAM_TOTAL_OUT_BEATS);
                wr_cmd_valid <= 1'b1;
                wr_strb <= {DATA_BYTES{1'b1}};
                wr_data_valid <= 1'b0;
                wr_data_last <= 1'b0;
            end else if (conv_start) begin
                for (c = 0; c < MAX_OUT_CH; c = c + 1) begin
                    for (y = 0; y < IMG_H; y = y + 1) begin
                        for (x = 0; x < IMG_W; x = x + 1) begin
                            output_tile[c][y][x] <= 8'sd0;
                        end
                    end
                end
            end

            if (frame_stream_mode_q && conv_valid) begin
                if (frame_half_full_q &&
                    !frame_word_pop &&
                    (frame_word_fifo_count_q >= FRAME_WRITE_FIFO_DEPTH)) begin
                    frame_writer_overflow_q <= 1'b1;
                    $fatal(1, "[%0t] ERROR: frame writer overflow in feature_map_pool.", $realtime);
                end else if (!frame_half_full_q) begin
                    for (c = 0; c < STREAM_OUT_CH; c = c + 1) begin
                        frame_half_word_q[c*8 +: 8] <= apply_conv_quant(
                            conv_out[c],
                            conv_bias[c],
                            conv_requant_m[c],
                            conv_requant_n[c],
                            conv_quant_enable,
                            conv_qmin,
                            conv_qmax,
                            output_shift
                        );
                    end
                    frame_half_full_q <= 1'b1;
                end else begin
                    frame_word_fifo[frame_word_fifo_wr_idx_q][255:0] <= frame_half_word_q;
                    for (c = 0; c < STREAM_OUT_CH; c = c + 1) begin
                        frame_word_fifo[frame_word_fifo_wr_idx_q][256 + c*8 +: 8] <= apply_conv_quant(
                            conv_out[c],
                            conv_bias[c],
                            conv_requant_m[c],
                            conv_requant_n[c],
                            conv_quant_enable,
                            conv_qmin,
                            conv_qmax,
                            output_shift
                        );
                    end
                    frame_half_full_q <= 1'b0;
                end
            end else if (conv_valid && (conv_x < IMG_W) && (conv_y < IMG_H)) begin
                for (c = 0; c < MAX_OUT_CH; c = c + 1) begin
                    output_tile[c][conv_y][conv_x] <= apply_conv_quant(
                        conv_out[c],
                        conv_bias[c],
                        conv_requant_m[c],
                        conv_requant_n[c],
                        conv_quant_enable,
                        conv_qmin,
                        conv_qmax,
                        output_shift
                    );
                end
            end

            if (store_start && !store_busy && frame_stream_mode_q) begin
                $display("[%0t] INFO: feature_map_pool frame-stream store_start layer=%0d dst=0x%08h total_beats=%0d",
                         $realtime, layer_id_q, dst_addr, STREAM_TOTAL_OUT_BEATS);
                store_busy <= 1'b1;
                frame_store_wait_q <= 1'b1;
                frame_conv_done_q <= 1'b1;
                frame_wr_resp_count_q <= 0;
            end else if (store_start && !store_busy) begin
                $display("[%0t] INFO: feature_map_pool tile/bypass store_start layer=%0d dst=0x%08h",
                         $realtime, layer_id_q, dst_addr);
                if (bypass_store) begin
                    active_out_ch_q <= result_channel_count(op_type_q, active_in_ch_q, active_out_ch_q);
                end else begin
                    active_out_ch_q <= clamp_positive(out_ch_cfg, MAX_OUT_CH);
                end
                store_busy          <= 1'b1;
                output_bytes_packed <= 0;
                total_output_bytes  <= (bypass_store ?
                    result_channel_count(op_type_q, active_in_ch_q, active_out_ch_q) :
                    clamp_positive(out_ch_cfg, MAX_OUT_CH)) * IMG_W * IMG_H;
                store_bank_sel_q    <= store_bank_sel;
                wr_cmd_addr         <= dst_addr;
                wr_cmd_beats        <= (((bypass_store ?
                    result_channel_count(op_type_q, active_in_ch_q, active_out_ch_q) :
                    clamp_positive(out_ch_cfg, MAX_OUT_CH)) * IMG_W * IMG_H) + DATA_BYTES - 1) / DATA_BYTES;
                wr_cmd_valid        <= 1'b1;
                wr_strb             <= {DATA_BYTES{1'b1}};
            end

            if (frame_stream_mode_q && wr_cmd_valid && wr_cmd_ready) begin
                wr_cmd_valid <= 1'b0;
                frame_wr_cmd_open_q <= 1'b1;
                frame_wr_burst_beats_sent_q <= 0;
            end else if (wr_cmd_valid && wr_cmd_ready) begin
                wr_cmd_valid  <= 1'b0;
                wr_data_valid <= 1'b1;
                for (lane = 0; lane < DATA_BYTES; lane = lane + 1) begin
                    flat_idx = lane;
                    if ((flat_idx < total_output_bytes) && (flat_idx < OUTPUT_BYTES_MAX)) begin
                        ch_idx = flat_idx / (IMG_W * IMG_H);
                        y_idx  = (flat_idx % (IMG_W * IMG_H)) / IMG_W;
                        x_idx  = flat_idx % IMG_W;
                        if (bypass_store) begin
                            src_y_idx = y_idx;
                            src_x_idx = x_idx;
                            if (op_type_q == OP_UPSAMPLE) begin
                                src_y_idx = y_idx >> 1;
                                src_x_idx = x_idx >> 1;
                            end
                            if (store_bank_sel_q) begin
                                wr_data[lane*8 +: 8] <= (ch_idx < MAX_IN_CH) ?
                                    apply_bypass_op(image_tile_bank1[ch_idx][src_y_idx][src_x_idx], op_type_q, layer_id_q) : 8'h00;
                            end else begin
                                wr_data[lane*8 +: 8] <= (ch_idx < MAX_IN_CH) ?
                                    apply_bypass_op(image_tile_bank0[ch_idx][src_y_idx][src_x_idx], op_type_q, layer_id_q) : 8'h00;
                            end
                        end else begin
                            wr_data[lane*8 +: 8] <= output_tile[ch_idx][y_idx][x_idx];
                        end
                    end else begin
                        wr_data[lane*8 +: 8] <= 8'h00;
                    end
                end
                wr_data_last <= (wr_cmd_beats == 16'd1);
            end

            if (frame_stream_mode_q && frame_wr_cmd_open_q && (frame_word_fifo_count_q > 0) && !wr_data_valid) begin
                wr_data <= frame_word_fifo[frame_word_fifo_rd_idx_q];
                wr_strb <= {DATA_BYTES{1'b1}};
                wr_data_last <= (frame_wr_burst_beats_sent_q == (frame_wr_burst_beats_q - 1));
                wr_data_valid <= 1'b1;
            end else if (store_busy && wr_data_valid && wr_data_ready) begin
                output_bytes_packed <= output_bytes_packed + DATA_BYTES;
                if (output_bytes_packed + DATA_BYTES >= total_output_bytes) begin
                    wr_data_valid <= 1'b0;
                    wr_data_last  <= 1'b0;
                end else begin
                    for (lane = 0; lane < DATA_BYTES; lane = lane + 1) begin
                        flat_idx = output_bytes_packed + DATA_BYTES + lane;
                        if ((flat_idx < total_output_bytes) && (flat_idx < OUTPUT_BYTES_MAX)) begin
                            ch_idx = flat_idx / (IMG_W * IMG_H);
                            y_idx  = (flat_idx % (IMG_W * IMG_H)) / IMG_W;
                            x_idx  = flat_idx % IMG_W;
                            if (bypass_store) begin
                                src_y_idx = y_idx;
                                src_x_idx = x_idx;
                                if (op_type_q == OP_UPSAMPLE) begin
                                    src_y_idx = y_idx >> 1;
                                    src_x_idx = x_idx >> 1;
                                end
                                if (store_bank_sel_q) begin
                                    wr_data[lane*8 +: 8] <= (ch_idx < MAX_IN_CH) ?
                                        apply_bypass_op(image_tile_bank1[ch_idx][src_y_idx][src_x_idx], op_type_q, layer_id_q) : 8'h00;
                                end else begin
                                    wr_data[lane*8 +: 8] <= (ch_idx < MAX_IN_CH) ?
                                        apply_bypass_op(image_tile_bank0[ch_idx][src_y_idx][src_x_idx], op_type_q, layer_id_q) : 8'h00;
                                end
                            end else begin
                                wr_data[lane*8 +: 8] <= output_tile[ch_idx][y_idx][x_idx];
                            end
                        end else begin
                            wr_data[lane*8 +: 8] <= 8'h00;
                        end
                    end
                    wr_data_last <= (output_bytes_packed + (2 * DATA_BYTES) >= total_output_bytes);
                end
            end

            if (frame_word_push && !frame_word_pop) begin
                frame_word_fifo_count_q <= frame_word_fifo_count_q + 1;
                if (frame_word_fifo_wr_idx_q == (FRAME_WRITE_FIFO_DEPTH - 1)) begin
                    frame_word_fifo_wr_idx_q <= 0;
                end else begin
                    frame_word_fifo_wr_idx_q <= frame_word_fifo_wr_idx_q + 1;
                end
            end else if (!frame_word_push && frame_word_pop) begin
                frame_word_fifo_count_q <= frame_word_fifo_count_q - 1;
                if (frame_word_fifo_rd_idx_q == (FRAME_WRITE_FIFO_DEPTH - 1)) begin
                    frame_word_fifo_rd_idx_q <= 0;
                end else begin
                    frame_word_fifo_rd_idx_q <= frame_word_fifo_rd_idx_q + 1;
                end
            end else if (frame_word_push && frame_word_pop) begin
                if (frame_word_fifo_wr_idx_q == (FRAME_WRITE_FIFO_DEPTH - 1)) begin
                    frame_word_fifo_wr_idx_q <= 0;
                end else begin
                    frame_word_fifo_wr_idx_q <= frame_word_fifo_wr_idx_q + 1;
                end
                if (frame_word_fifo_rd_idx_q == (FRAME_WRITE_FIFO_DEPTH - 1)) begin
                    frame_word_fifo_rd_idx_q <= 0;
                end else begin
                    frame_word_fifo_rd_idx_q <= frame_word_fifo_rd_idx_q + 1;
                end
            end

            if (frame_stream_mode_q && wr_data_valid && wr_data_ready) begin
                wr_data_valid <= 1'b0;
                wr_data_last <= 1'b0;
                if ((frame_wr_burst_beats_sent_q + 1) >= frame_wr_burst_beats_q) begin
                    frame_wr_cmd_open_q <= 1'b0;
                    frame_wr_wait_resp_q <= 1'b1;
                    frame_wr_addr_q <= frame_wr_addr_q + (frame_wr_burst_beats_q * DATA_BYTES);
                    frame_wr_beats_remaining_q <= frame_wr_beats_remaining_q - frame_wr_burst_beats_q;
                end
                frame_wr_burst_beats_sent_q <= frame_wr_burst_beats_sent_q + 1;
            end

            if (frame_stream_mode_q && frame_wr_wait_resp_q && wr_done) begin
                if (frame_wr_resp_count_q < 4) begin
                    $display("[%0t] INFO: frame store wr_done remaining_beats=%0d next_addr=0x%08h fifo_count=%0d half=%0b",
                             $realtime, frame_wr_beats_remaining_q, frame_wr_addr_q,
                             frame_word_fifo_count_q, frame_half_full_q);
                end
                frame_wr_resp_count_q <= frame_wr_resp_count_q + 1;
                frame_wr_wait_resp_q <= 1'b0;
                if (frame_wr_beats_remaining_q > 0) begin
                    frame_wr_burst_beats_q <= limited_stream_burst(frame_wr_beats_remaining_q);
                    wr_cmd_addr <= frame_wr_addr_q;
                    wr_cmd_beats <= limited_stream_burst(frame_wr_beats_remaining_q);
                    wr_cmd_valid <= 1'b1;
                end
            end else if (!frame_stream_mode_q && store_busy && wr_done) begin
                $display("[%0t] INFO: tile/bypass store_done via wr_done total_output_bytes=%0d",
                         $realtime, total_output_bytes);
                store_busy    <= 1'b0;
                store_done    <= 1'b1;
                wr_data_valid <= 1'b0;
                wr_data_last  <= 1'b0;
            end

            if (frame_stream_mode_q &&
                frame_store_wait_q &&
                frame_conv_done_q &&
                !frame_half_full_q &&
                (frame_word_fifo_count_q == 0) &&
                !wr_data_valid &&
                !frame_wr_wait_resp_q &&
                !frame_wr_cmd_open_q &&
                !wr_cmd_valid &&
                (frame_wr_beats_remaining_q == 0)) begin
                $display("[%0t] INFO: frame stream store_done final drain reached.",
                         $realtime);
                store_busy <= 1'b0;
                store_done <= 1'b1;
                frame_store_wait_q <= 1'b0;
            end
        end
    end
endmodule
