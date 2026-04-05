module conv6_mac_core #(
    parameter CHANNELS = 3,
    parameter OUT_CHANNELS = 16,
    parameter KERNEL_ELEMS = 36,
    parameter INPUT_UNSIGNED = 0
)(
    input wire clk,
    input wire rst_n,
    input wire signed [7:0] window_data [0:CHANNELS-1][0:KERNEL_ELEMS-1],
    input wire valid_window,
    input wire [15:0] x_coord,
    input wire [15:0] y_coord,
    input wire signed [7:0] weight_in [0:OUT_CHANNELS-1][0:CHANNELS-1][0:KERNEL_ELEMS-1],
    output reg signed [31:0] conv_out [0:OUT_CHANNELS-1],
    output reg valid_out,
    output reg [15:0] x_out,
    output reg [15:0] y_out
);
    integer oc;
    integer ic;
    integer ke;
    integer acc;
    reg signed [8:0] pixel_value;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            valid_out <= 1'b0;
            x_out <= 16'd0;
            y_out <= 16'd0;
            for (oc = 0; oc < OUT_CHANNELS; oc = oc + 1) begin
                conv_out[oc] <= 32'sd0;
            end
        end else begin
            valid_out <= valid_window;
            x_out <= x_coord;
            y_out <= y_coord;
            for (oc = 0; oc < OUT_CHANNELS; oc = oc + 1) begin
                acc = 0;
                for (ic = 0; ic < CHANNELS; ic = ic + 1) begin
                    for (ke = 0; ke < KERNEL_ELEMS; ke = ke + 1) begin
                        if (INPUT_UNSIGNED != 0) begin
                            pixel_value = $signed({1'b0, window_data[ic][ke]});
                        end else begin
                            pixel_value = window_data[ic][ke];
                        end
                        acc = acc + (pixel_value * weight_in[oc][ic][ke]);
                    end
                end
                conv_out[oc] <= acc;
            end
        end
    end
endmodule
