module frame_stream6_window_gen #(
    parameter FRAME_W = 640,
    parameter FRAME_H = 640,
    parameter IN_CH = 3,
    parameter KERNEL = 6,
    parameter STRIDE = 2,
    parameter PAD = 2
)(
    input  wire clk,
    input  wire rst_n,
    input  wire start,
    input  wire pixel_valid,
    output reg  pixel_ready,
    input  wire [7:0] pixel_in [0:IN_CH-1],
    output reg  signed [7:0] window_data [0:IN_CH-1][0:KERNEL*KERNEL-1],
    output reg  valid_window,
    output reg  [15:0] window_x,
    output reg  [15:0] window_y,
    output reg  done
);
    localparam int OUT_W = ((FRAME_W + (2 * PAD) - KERNEL) / STRIDE) + 1;
    localparam int OUT_H = ((FRAME_H + (2 * PAD) - KERNEL) / STRIDE) + 1;
    localparam int UNLOCK_OFFSET = KERNEL - 1 - PAD;
    localparam int LAST_LOAD_UNLOCK_ROW =
        ((FRAME_H - 1) >= UNLOCK_OFFSET) ? (((FRAME_H - 1) - UNLOCK_OFFSET) / STRIDE) : -1;
    localparam int FLUSH_START_ROW = LAST_LOAD_UNLOCK_ROW + 1;

    typedef enum logic [2:0] {
        ST_IDLE      = 3'd0,
        ST_LOAD      = 3'd1,
        ST_EMIT_ROW  = 3'd2,
        ST_FLUSH     = 3'd3,
        ST_DONE      = 3'd4
    } state_t;

    state_t state;
    reg emit_resume_flush;
    reg [7:0] line_buf [0:IN_CH-1][0:KERNEL-1][0:FRAME_W-1];

    integer load_x;
    integer load_y;
    integer emit_row_idx;
    integer emit_col_idx;
    integer flush_row_idx;

    integer ch;
    integer row_slot;
    integer col_idx;
    integer ky;
    integer kx;
    integer src_y;
    integer src_x;
    integer row_to_schedule;
    logic row_unlocks_now;

    always @(*) begin
        pixel_ready = 1'b0;
        valid_window = 1'b0;
        window_x = 16'd0;
        window_y = 16'd0;
        done = 1'b0;

        for (ch = 0; ch < IN_CH; ch = ch + 1) begin
            for (ky = 0; ky < KERNEL; ky = ky + 1) begin
                for (kx = 0; kx < KERNEL; kx = kx + 1) begin
                    window_data[ch][(ky * KERNEL) + kx] = 8'sd0;
                end
            end
        end

        case (state)
            ST_LOAD: begin
                pixel_ready = 1'b1;
            end

            ST_EMIT_ROW: begin
                valid_window = 1'b1;
                window_x = emit_col_idx[15:0];
                window_y = emit_row_idx[15:0];
                for (ch = 0; ch < IN_CH; ch = ch + 1) begin
                    for (ky = 0; ky < KERNEL; ky = ky + 1) begin
                        for (kx = 0; kx < KERNEL; kx = kx + 1) begin
                            src_y = (emit_row_idx * STRIDE) + ky - PAD;
                            src_x = (emit_col_idx * STRIDE) + kx - PAD;
                            if ((src_y >= 0) && (src_y < FRAME_H) &&
                                (src_x >= 0) && (src_x < FRAME_W)) begin
                                window_data[ch][(ky * KERNEL) + kx] =
                                    $signed(line_buf[ch][src_y % KERNEL][src_x]);
                            end
                        end
                    end
                end
            end

            ST_DONE: begin
                done = 1'b1;
            end

            default: begin
            end
        endcase
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= ST_IDLE;
            emit_resume_flush <= 1'b0;
            load_x <= 0;
            load_y <= 0;
            emit_row_idx <= 0;
            emit_col_idx <= 0;
            flush_row_idx <= FLUSH_START_ROW;
            for (ch = 0; ch < IN_CH; ch = ch + 1) begin
                for (row_slot = 0; row_slot < KERNEL; row_slot = row_slot + 1) begin
                    for (col_idx = 0; col_idx < FRAME_W; col_idx = col_idx + 1) begin
                        line_buf[ch][row_slot][col_idx] <= 8'd0;
                    end
                end
            end
        end else begin
            case (state)
                ST_IDLE: begin
                    if (start) begin
                        load_x <= 0;
                        load_y <= 0;
                        emit_row_idx <= 0;
                        emit_col_idx <= 0;
                        flush_row_idx <= FLUSH_START_ROW;
                        emit_resume_flush <= 1'b0;
                        state <= ST_LOAD;
                    end
                end

                ST_LOAD: begin
                    if (pixel_valid) begin
                        for (ch = 0; ch < IN_CH; ch = ch + 1) begin
                            line_buf[ch][load_y % KERNEL][load_x] <= pixel_in[ch];
                        end

                        if (load_x == (FRAME_W - 1)) begin
                            row_unlocks_now = (load_y >= UNLOCK_OFFSET) &&
                                              (((load_y - UNLOCK_OFFSET) % STRIDE) == 0);
                            row_to_schedule = row_unlocks_now ? ((load_y - UNLOCK_OFFSET) / STRIDE) : 0;

                            if (load_y == (FRAME_H - 1)) begin
                                if (row_unlocks_now) begin
                                    emit_row_idx <= row_to_schedule;
                                    emit_col_idx <= 0;
                                    emit_resume_flush <= 1'b1;
                                    flush_row_idx <= row_to_schedule + 1;
                                    state <= ST_EMIT_ROW;
                                end else begin
                                    flush_row_idx <= FLUSH_START_ROW;
                                    state <= ST_FLUSH;
                                end
                            end else if (row_unlocks_now) begin
                                emit_row_idx <= row_to_schedule;
                                emit_col_idx <= 0;
                                emit_resume_flush <= 1'b0;
                                load_x <= 0;
                                load_y <= load_y + 1;
                                state <= ST_EMIT_ROW;
                            end else begin
                                load_x <= 0;
                                load_y <= load_y + 1;
                            end
                        end else begin
                            load_x <= load_x + 1;
                        end
                    end
                end

                ST_EMIT_ROW: begin
                    if (emit_col_idx == (OUT_W - 1)) begin
                        if (emit_resume_flush) begin
                            state <= ST_FLUSH;
                        end else begin
                            state <= ST_LOAD;
                        end
                        emit_col_idx <= 0;
                    end else begin
                        emit_col_idx <= emit_col_idx + 1;
                    end
                end

                ST_FLUSH: begin
                    if (flush_row_idx < OUT_H) begin
                        emit_row_idx <= flush_row_idx;
                        emit_col_idx <= 0;
                        emit_resume_flush <= 1'b1;
                        flush_row_idx <= flush_row_idx + 1;
                        state <= ST_EMIT_ROW;
                    end else begin
                        state <= ST_DONE;
                    end
                end

                ST_DONE: begin
                    state <= ST_IDLE;
                end

                default: begin
                    state <= ST_IDLE;
                end
            endcase
        end
    end
endmodule
