module conv_win # (
    parameter IMG_W = 16,
    parameter IMG_H = 16,
    parameter CHANNELS = 3
)(
    input wire clk,
    input wire rst_n,
    input wire enable,
    input wire signed [7:0] image_in [0:CHANNELS-1][0:IMG_H-1][0:IMG_W-1],
    output reg signed [7:0] window_data[0:CHANNELS-1][0:8],
    output reg valid_window,
    output reg done,
    output reg [15:0] x_coord,
    output reg [15:0] y_coord
);

    reg [7:0] line_buffer_1 [0:CHANNELS-1][0:IMG_W-1];
    reg [7:0] line_buffer_2 [0:CHANNELS-1][0:IMG_W-1];
    reg [7:0] shift_reg [0:CHANNELS-1][0:2][0:2];
    reg [7:0] current_pixel [0:CHANNELS-1];

    integer pixel_idx;
    integer center_idx;
    integer c_rd;
    integer c_shift;
    integer j;
    integer init_c;
    integer init_y;
    integer init_x;
    integer c_pack;
    integer r_pack;
    integer col_pack;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            pixel_idx <= 0;
            done <= 1'b0;
        end else begin
            done <= 1'b0;
            if (!enable) begin
                pixel_idx <= 0;
            end else if (pixel_idx < IMG_W * IMG_H + IMG_W + 2) begin
                pixel_idx <= pixel_idx + 1;
                if (pixel_idx == IMG_W * IMG_H + IMG_W + 1) begin
                    done <= 1'b1;
                end
            end
        end
    end

    always @(*) begin
        valid_window = 1'b0;
        if (enable) begin
            if (center_idx >= 0 && center_idx < IMG_W * IMG_H) begin
                valid_window = 1'b1;
            end
        end
    end

    always @(*) begin
        for (c_rd = 0; c_rd < CHANNELS; c_rd = c_rd + 1) begin
            if (enable && pixel_idx < IMG_W * IMG_H) begin
                current_pixel[c_rd] = image_in[c_rd][pixel_idx / IMG_W][pixel_idx % IMG_W];
            end else begin
                current_pixel[c_rd] = 8'd0;
            end
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (init_c = 0; init_c < CHANNELS; init_c = init_c + 1) begin
                for (init_x = 0; init_x < IMG_W; init_x = init_x + 1) begin
                    line_buffer_1[init_c][init_x] <= 8'd0;
                    line_buffer_2[init_c][init_x] <= 8'd0;
                end
                for (init_y = 0; init_y < 3; init_y = init_y + 1) begin
                    for (init_x = 0; init_x < 3; init_x = init_x + 1) begin
                        shift_reg[init_c][init_y][init_x] <= 8'd0;
                    end
                end
            end
        end else if (!enable) begin
            for (init_c = 0; init_c < CHANNELS; init_c = init_c + 1) begin
                for (init_x = 0; init_x < IMG_W; init_x = init_x + 1) begin
                    line_buffer_1[init_c][init_x] <= 8'd0;
                    line_buffer_2[init_c][init_x] <= 8'd0;
                end
                for (init_y = 0; init_y < 3; init_y = init_y + 1) begin
                    for (init_x = 0; init_x < 3; init_x = init_x + 1) begin
                        shift_reg[init_c][init_y][init_x] <= 8'd0;
                    end
                end
            end
        end else begin
            for (c_shift = 0; c_shift < CHANNELS; c_shift = c_shift + 1) begin
                for (j = IMG_W-1; j > 0; j = j - 1) begin
                    line_buffer_2[c_shift][j] <= line_buffer_2[c_shift][j-1];
                end
                line_buffer_2[c_shift][0] <= line_buffer_1[c_shift][IMG_W-1];

                for (j = IMG_W-1; j > 0; j = j - 1) begin
                    line_buffer_1[c_shift][j] <= line_buffer_1[c_shift][j-1];
                end
                line_buffer_1[c_shift][0] <= current_pixel[c_shift];

                shift_reg[c_shift][0][0] <= shift_reg[c_shift][0][1];
                shift_reg[c_shift][0][1] <= shift_reg[c_shift][0][2];
                shift_reg[c_shift][0][2] <= line_buffer_2[c_shift][IMG_W-1];
                shift_reg[c_shift][1][0] <= shift_reg[c_shift][1][1];
                shift_reg[c_shift][1][1] <= shift_reg[c_shift][1][2];
                shift_reg[c_shift][1][2] <= line_buffer_1[c_shift][IMG_W-1];
                shift_reg[c_shift][2][0] <= shift_reg[c_shift][2][1];
                shift_reg[c_shift][2][1] <= shift_reg[c_shift][2][2];
                shift_reg[c_shift][2][2] <= current_pixel[c_shift];
            end
        end
    end

    always @(*) begin
        for (c_pack = 0; c_pack < CHANNELS; c_pack = c_pack + 1) begin
            for (r_pack = 0; r_pack < 3; r_pack = r_pack + 1) begin
                for (col_pack = 0; col_pack < 3; col_pack = col_pack + 1) begin
                    window_data[c_pack][r_pack*3 + col_pack] = shift_reg[c_pack][r_pack][col_pack];
                end
            end
        end

        center_idx = pixel_idx - (IMG_W + 1);
        if (enable && center_idx >= 0 && center_idx < IMG_W * IMG_H) begin
            x_coord = center_idx % IMG_W;
            y_coord = center_idx / IMG_W;
        end else begin
            x_coord = 16'hFFFF;
            y_coord = 16'hFFFF;
        end
    end
endmodule
