module frame_conv6_first_layer #(
    parameter FRAME_W = 640,
    parameter FRAME_H = 640,
    parameter IN_CH = 3,
    parameter OUT_CH = 32,
    parameter KERNEL = 6,
    parameter STRIDE = 2,
    parameter PAD = 2,
    parameter Q_MIN = -64,
    parameter Q_MAX = 63
)(
    input  wire clk,
    input  wire rst_n,
    input  wire start,
    input  wire pixel_valid,
    output wire pixel_ready,
    input  wire [7:0] pixel_in [0:IN_CH-1],
    input  wire signed [7:0] weight_in [0:OUT_CH-1][0:IN_CH-1][0:KERNEL*KERNEL-1],
    input  wire signed [31:0] bias_in [0:OUT_CH-1],
    input  wire signed [15:0] requant_m_in [0:OUT_CH-1],
    input  wire signed [7:0] requant_n_in [0:OUT_CH-1],
    output reg  out_valid,
    output reg  [15:0] out_x,
    output reg  [15:0] out_y,
    output reg  signed [7:0] out_data [0:OUT_CH-1],
    output wire done
);
    wire signed [7:0] window_data [0:IN_CH-1][0:KERNEL*KERNEL-1];
    wire valid_window;
    wire [15:0] window_x;
    wire [15:0] window_y;
    wire signed [31:0] conv_out_raw [0:OUT_CH-1];
    wire conv_out_valid;
    wire [15:0] conv_out_x;
    wire [15:0] conv_out_y;

    integer oc;

    function automatic logic signed [31:0] rsr_i32(
        input logic signed [31:0] value,
        input integer shift_bits
    );
        logic signed [31:0] offset;
        logic signed [31:0] sign_term;
        logic signed [31:0] y_add;
        begin
            if (shift_bits <= 0) begin
                rsr_i32 = value;
            end else begin
                offset = 32'sd1 <<< (shift_bits - 1);
                sign_term = value >>> 31;
                y_add = value + (offset - sign_term);
                rsr_i32 = y_add >>> shift_bits;
            end
        end
    endfunction

    function automatic logic signed [7:0] apply_conv_quant(
        input logic signed [31:0] acc_value_f,
        input logic signed [31:0] bias_value_f,
        input logic signed [15:0] requant_m_f,
        input logic signed [7:0] requant_n_f
    );
        logic signed [31:0] accum_with_bias;
        logic signed [31:0] mul_value;
        logic signed [31:0] quantized_value;
        integer shift_bits;
        begin
            accum_with_bias = acc_value_f + bias_value_f;
            mul_value = accum_with_bias * requant_m_f;
            if (requant_n_f < 0) begin
                shift_bits = -requant_n_f;
                quantized_value = rsr_i32(mul_value, shift_bits);
            end else if (requant_n_f > 0) begin
                quantized_value = mul_value <<< requant_n_f;
            end else begin
                quantized_value = mul_value;
            end

            if (quantized_value > Q_MAX) begin
                apply_conv_quant = Q_MAX[7:0];
            end else if (quantized_value < Q_MIN) begin
                apply_conv_quant = Q_MIN[7:0];
            end else begin
                apply_conv_quant = quantized_value[7:0];
            end
        end
    endfunction

    frame_stream6_window_gen #(
        .FRAME_W(FRAME_W),
        .FRAME_H(FRAME_H),
        .IN_CH(IN_CH),
        .KERNEL(KERNEL),
        .STRIDE(STRIDE),
        .PAD(PAD)
    ) u_frame_stream6_window_gen (
        .clk(clk),
        .rst_n(rst_n),
        .start(start),
        .pixel_valid(pixel_valid),
        .pixel_ready(pixel_ready),
        .pixel_in(pixel_in),
        .window_data(window_data),
        .valid_window(valid_window),
        .window_x(window_x),
        .window_y(window_y),
        .done(done)
    );

    conv6_mac_core #(
        .CHANNELS(IN_CH),
        .OUT_CHANNELS(OUT_CH),
        .KERNEL_ELEMS(KERNEL * KERNEL),
        .INPUT_UNSIGNED(1)
    ) u_conv6_mac_core (
        .clk(clk),
        .rst_n(rst_n),
        .window_data(window_data),
        .valid_window(valid_window),
        .x_coord(window_x),
        .y_coord(window_y),
        .weight_in(weight_in),
        .conv_out(conv_out_raw),
        .valid_out(conv_out_valid),
        .x_out(conv_out_x),
        .y_out(conv_out_y)
    );

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            out_valid <= 1'b0;
            out_x <= 16'd0;
            out_y <= 16'd0;
            for (oc = 0; oc < OUT_CH; oc = oc + 1) begin
                out_data[oc] <= 8'sd0;
            end
        end else begin
            out_valid <= conv_out_valid;
            out_x <= conv_out_x;
            out_y <= conv_out_y;
            for (oc = 0; oc < OUT_CH; oc = oc + 1) begin
                out_data[oc] <= apply_conv_quant(
                    conv_out_raw[oc],
                    bias_in[oc],
                    requant_m_in[oc],
                    requant_n_in[oc]
                );
            end
        end
    end
endmodule
