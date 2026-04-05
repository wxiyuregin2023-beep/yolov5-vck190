module conv6 #(
    parameter IMG_W = 16,
    parameter IMG_H = 16,
    parameter CHANNELS = 3,
    parameter OUT_CHANNELS = 16
)(
    input wire clk,
    input wire rst_n,
    input wire start,
    input wire signed [7:0] image_in [0:CHANNELS-1][0:IMG_H-1][0:IMG_W-1],
    input wire signed [7:0] weight_in [0:OUT_CHANNELS-1][0:CHANNELS-1][0:35],
    output wire signed [31:0] conv_out [0:OUT_CHANNELS-1],
    output wire valid_out,
    output wire [15:0] out_x,
    output wire [15:0] out_y,
    output wire done
);
    wire signed [7:0] window_data [0:CHANNELS-1][0:35];
    wire valid_window;
    wire win_done;
    wire [15:0] x_coord;
    wire [15:0] y_coord;
    reg active;
    reg done_d;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            active <= 1'b0;
            done_d <= 1'b0;
        end else begin
            done_d <= win_done;
            if (start) begin
                active <= 1'b1;
            end else if (win_done) begin
                active <= 1'b0;
            end
        end
    end

    assign done = done_d;

    conv6_win #(
        .IMG_W(IMG_W),
        .IMG_H(IMG_H),
        .CHANNELS(CHANNELS)
    ) u_conv6_win (
        .clk(clk),
        .rst_n(rst_n),
        .enable(active),
        .image_in(image_in),
        .window_data(window_data),
        .valid_window(valid_window),
        .done(win_done),
        .x_coord(x_coord),
        .y_coord(y_coord)
    );

    conv6_mac_core #(
        .CHANNELS(CHANNELS),
        .OUT_CHANNELS(OUT_CHANNELS)
    ) u_conv6_mac_core (
        .clk(clk),
        .rst_n(rst_n),
        .window_data(window_data),
        .valid_window(valid_window),
        .x_coord(x_coord),
        .y_coord(y_coord),
        .weight_in(weight_in),
        .conv_out(conv_out),
        .valid_out(valid_out),
        .x_out(out_x),
        .y_out(out_y)
    );
endmodule
