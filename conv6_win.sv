module conv6_win #(
    parameter IMG_W = 16,
    parameter IMG_H = 16,
    parameter CHANNELS = 3,
    parameter KERNEL = 6,
    parameter STRIDE = 2,
    parameter PAD = 2
)(
    input wire clk,
    input wire rst_n,
    input wire enable,
    input wire signed [7:0] image_in [0:CHANNELS-1][0:IMG_H-1][0:IMG_W-1],
    output reg signed [7:0] window_data [0:CHANNELS-1][0:KERNEL*KERNEL-1],
    output reg valid_window,
    output reg done,
    output reg [15:0] x_coord,
    output reg [15:0] y_coord
);
    localparam int OUT_W = ((IMG_W + (2 * PAD) - KERNEL) / STRIDE) + 1;
    localparam int OUT_H = ((IMG_H + (2 * PAD) - KERNEL) / STRIDE) + 1;

    integer out_idx;
    integer c;
    integer ky;
    integer kx;
    integer src_y;
    integer src_x;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            out_idx <= 0;
            done <= 1'b0;
        end else begin
            done <= 1'b0;
            if (!enable) begin
                out_idx <= 0;
            end else if (out_idx < (OUT_W * OUT_H)) begin
                if (out_idx == (OUT_W * OUT_H - 1)) begin
                    done <= 1'b1;
                end
                out_idx <= out_idx + 1;
            end
        end
    end

    always @* begin
        valid_window = 1'b0;
        x_coord = 16'hffff;
        y_coord = 16'hffff;
        if (enable && (out_idx < (OUT_W * OUT_H))) begin
            valid_window = 1'b1;
            x_coord = out_idx % OUT_W;
            y_coord = out_idx / OUT_W;
        end

        for (c = 0; c < CHANNELS; c = c + 1) begin
            for (ky = 0; ky < KERNEL; ky = ky + 1) begin
                for (kx = 0; kx < KERNEL; kx = kx + 1) begin
                    src_y = (y_coord * STRIDE) + ky - PAD;
                    src_x = (x_coord * STRIDE) + kx - PAD;
                    if (valid_window &&
                        (src_y >= 0) && (src_y < IMG_H) &&
                        (src_x >= 0) && (src_x < IMG_W)) begin
                        window_data[c][ky*KERNEL + kx] = image_in[c][src_y][src_x];
                    end else begin
                        window_data[c][ky*KERNEL + kx] = 8'sd0;
                    end
                end
            end
        end
    end
endmodule
