module conv_mac_core # (
    parameter IMG_W = 16,
    parameter IMG_H = 16,
    parameter CHANNELS = 3,
    parameter OUT_CHANNELS = 16
)(
    input wire clk,
    input wire rst_n,
    input wire signed [7:0] window_data [0:CHANNELS-1][0:8],
    input wire valid_window,
    input wire [15:0] x_coord,
    input wire [15:0] y_coord,
    input wire [3:0] stride_cfg,
    input wire signed [7:0] weight_in[0:OUT_CHANNELS-1][0:CHANNELS-1][0:8],
    output reg signed [31:0] conv_out [0:OUT_CHANNELS-1],
    output reg valid_out,
    output reg [15:0] x_out,
    output reg [15:0] y_out
);
    reg [15:0] x_coord_shift;
    reg [15:0] y_coord_shift;
    reg [15:0] x_coord_pipe [0:3];
    reg [15:0] y_coord_pipe [0:3];
    reg signed [7:0] window_padded [0:CHANNELS-1][0:8];
    reg signed [7:0] weights [0:OUT_CHANNELS-1][0:CHANNELS-1][0:8];
    reg signed [15:0] mult_result [0:OUT_CHANNELS-1][0:CHANNELS-1][0:8];
    reg signed [19:0] channel_sum [0:OUT_CHANNELS-1][0:CHANNELS-1];
    reg signed [31:0] sum_comb [0:OUT_CHANNELS-1];
    reg [3:0] valid_shift_reg;
    wire use_stride2;

    integer oc;
    integer c;
    integer i;
    integer j;

    assign use_stride2 = (stride_cfg == 4'd2);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            x_coord_shift <= 16'd0;
            y_coord_shift <= 16'd0;
        end else begin
            x_coord_shift <= x_coord;
            y_coord_shift <= y_coord;
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (c = 0; c < CHANNELS; c = c + 1) begin
                for (i = 0; i < 9; i = i + 1) begin
                    window_padded[c][i] <= 8'd0;
                end
            end
            for (oc = 0; oc < OUT_CHANNELS; oc = oc + 1) begin
                for (c = 0; c < CHANNELS; c = c + 1) begin
                    for (i = 0; i < 9; i = i + 1) begin
                        weights[oc][c][i] <= 8'sd0;
                    end
                end
            end
        end else begin
            for (c = 0; c < CHANNELS; c = c + 1) begin
                for (i = 0; i < 9; i = i + 1) begin
                    if ((y_coord_shift == 0 && i < 3) ||
                        (y_coord_shift == IMG_H - 1 && i > 5) ||
                        (x_coord_shift == 0 && (i % 3 == 0)) ||
                        (x_coord_shift == IMG_W - 1 && (i % 3 == 2))) begin
                        window_padded[c][i] <= 8'd0;
                    end else begin
                        window_padded[c][i] <= window_data[c][i];
                    end
                end
            end
            for (oc = 0; oc < OUT_CHANNELS; oc = oc + 1) begin
                for (c = 0; c < CHANNELS; c = c + 1) begin
                    for (i = 0; i < 9; i = i + 1) begin
                        weights[oc][c][i] <= weight_in[oc][c][i];
                    end
                end
            end
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (oc = 0; oc < OUT_CHANNELS; oc = oc + 1) begin
                for (c = 0; c < CHANNELS; c = c + 1) begin
                    for (i = 0; i < 9; i = i + 1) begin
                        mult_result[oc][c][i] <= 16'sd0;
                    end
                end
            end
        end else begin
            for (oc = 0; oc < OUT_CHANNELS; oc = oc + 1) begin
                for (c = 0; c < CHANNELS; c = c + 1) begin
                    for (i = 0; i < 9; i = i + 1) begin
                        mult_result[oc][c][i] <= window_padded[c][i] * weights[oc][c][i];
                    end
                end
            end
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (oc = 0; oc < OUT_CHANNELS; oc = oc + 1) begin
                for (c = 0; c < CHANNELS; c = c + 1) begin
                    channel_sum[oc][c] <= 20'sd0;
                end
            end
        end else begin
            for (oc = 0; oc < OUT_CHANNELS; oc = oc + 1) begin
                for (c = 0; c < CHANNELS; c = c + 1) begin
                    channel_sum[oc][c] <= mult_result[oc][c][0] + mult_result[oc][c][1] + mult_result[oc][c][2] +
                                          mult_result[oc][c][3] + mult_result[oc][c][4] + mult_result[oc][c][5] +
                                          mult_result[oc][c][6] + mult_result[oc][c][7] + mult_result[oc][c][8];
                end
            end
        end
    end

    always @(*) begin
        for (oc = 0; oc < OUT_CHANNELS; oc = oc + 1) begin
            sum_comb[oc] = 32'sd0;
            for (j = 0; j < CHANNELS; j = j + 1) begin
                sum_comb[oc] = sum_comb[oc] + channel_sum[oc][j];
            end
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (oc = 0; oc < OUT_CHANNELS; oc = oc + 1) begin
                conv_out[oc] <= 32'sd0;
            end
        end else begin
            for (oc = 0; oc < OUT_CHANNELS; oc = oc + 1) begin
                conv_out[oc] <= sum_comb[oc];
            end
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            valid_shift_reg <= 4'b0000;
            valid_out <= 1'b0;
            x_out <= 16'd0;
            y_out <= 16'd0;
            x_coord_pipe[0] <= 16'd0;
            x_coord_pipe[1] <= 16'd0;
            x_coord_pipe[2] <= 16'd0;
            x_coord_pipe[3] <= 16'd0;
            y_coord_pipe[0] <= 16'd0;
            y_coord_pipe[1] <= 16'd0;
            y_coord_pipe[2] <= 16'd0;
            y_coord_pipe[3] <= 16'd0;
        end else begin
            valid_shift_reg[0] <= valid_window;
            valid_shift_reg[1] <= valid_shift_reg[0];
            valid_shift_reg[2] <= valid_shift_reg[1];
            valid_shift_reg[3] <= valid_shift_reg[2];
            x_coord_pipe[0] <= x_coord_shift;
            x_coord_pipe[1] <= x_coord_pipe[0];
            x_coord_pipe[2] <= x_coord_pipe[1];
            x_coord_pipe[3] <= x_coord_pipe[2];
            y_coord_pipe[0] <= y_coord_shift;
            y_coord_pipe[1] <= y_coord_pipe[0];
            y_coord_pipe[2] <= y_coord_pipe[1];
            y_coord_pipe[3] <= y_coord_pipe[2];
            // conv_out is valid on the same cycle as the delayed valid flag,
            // but the coordinate path was one stage too deep.
            if (use_stride2) begin
                valid_out <= valid_shift_reg[3] &&
                             (x_coord_pipe[2][0] == 1'b0) &&
                             (y_coord_pipe[2][0] == 1'b0);
                x_out <= x_coord_pipe[2] >> 1;
                y_out <= y_coord_pipe[2] >> 1;
            end else begin
                valid_out <= valid_shift_reg[3];
                x_out <= x_coord_pipe[2];
                y_out <= y_coord_pipe[2];
            end
        end
    end
endmodule
