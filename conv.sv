module conv # (
    parameter IMG_W = 16,
    parameter IMG_H = 16,
    parameter FRAME_W = 640,
    parameter FRAME_H = 640,
    parameter CHANNELS = 3,
    parameter OUT_CHANNELS = 16,
    parameter KERNEL_ELEMS = 36
)(
    input wire clk,
    input wire rst_n,
    input wire start,
    input wire [3:0] kernel_cfg,
    input wire [3:0] stride_cfg,
    input wire signed [7:0] image_in [0:CHANNELS-1][0:IMG_H-1][0:IMG_W-1],
    input wire frame_stream_enable,
    input wire frame_pixel_valid,
    output wire frame_pixel_ready,
    input wire [7:0] frame_pixel_in [0:2],
    input wire signed [7:0] weight_in[0:OUT_CHANNELS-1][0:CHANNELS-1][0:KERNEL_ELEMS-1],
    output wire signed [31:0] conv_out[0:OUT_CHANNELS-1],
    output wire valid_out,
    output wire [15:0] out_x,
    output wire [15:0] out_y,
    output wire done
);
    wire use_kernel6;
    wire signed [7:0] window_data [0:CHANNELS-1][0:8];
    logic signed [7:0] weight_in_3x3 [0:OUT_CHANNELS-1][0:CHANNELS-1][0:8];
    wire [15:0] x_coord;
    wire [15:0] y_coord;
    wire valid_window;
    wire win_done;
    wire signed [31:0] conv_out_3x3 [0:OUT_CHANNELS-1];
    wire valid_out_3x3;
    wire [15:0] out_x_3x3;
    wire [15:0] out_y_3x3;
    wire done_3x3;
    wire signed [31:0] conv_out_6x6 [0:OUT_CHANNELS-1];
    wire valid_out_6x6;
    wire [15:0] out_x_6x6;
    wire [15:0] out_y_6x6;
    wire done_6x6;
    localparam int FRAME_IN_CH = 3;
    localparam int FRAME_OUT_CH = 32;
    wire signed [7:0] frame_window_data [0:FRAME_IN_CH-1][0:35];
    wire frame_valid_window;
    wire [15:0] frame_window_x;
    wire [15:0] frame_window_y;
    wire frame_done_raw;
    wire signed [31:0] conv_out_frame_raw [0:FRAME_OUT_CH-1];
    wire valid_out_frame;
    wire [15:0] out_x_frame;
    wire [15:0] out_y_frame;
    logic signed [7:0] weight_in_frame [0:FRAME_OUT_CH-1][0:FRAME_IN_CH-1][0:35];
    wire signed [31:0] conv_out_frame [0:OUT_CHANNELS-1];
    reg active;
    reg [3:0] done_pipe;
    reg use_kernel6_q;
    reg use_frame_mode_q;
    reg [3:0] stride_cfg_q;
    integer oc_copy;
    integer ic_copy;
    integer ke_copy;

    assign use_kernel6 = (kernel_cfg == 4'd6);

    always @* begin
        for (oc_copy = 0; oc_copy < OUT_CHANNELS; oc_copy = oc_copy + 1) begin
            for (ic_copy = 0; ic_copy < CHANNELS; ic_copy = ic_copy + 1) begin
                for (ke_copy = 0; ke_copy < 9; ke_copy = ke_copy + 1) begin
                    weight_in_3x3[oc_copy][ic_copy][ke_copy] = weight_in[oc_copy][ic_copy][ke_copy];
                end
            end
        end
    end

    always @* begin
        for (oc_copy = 0; oc_copy < FRAME_OUT_CH; oc_copy = oc_copy + 1) begin
            for (ic_copy = 0; ic_copy < FRAME_IN_CH; ic_copy = ic_copy + 1) begin
                for (ke_copy = 0; ke_copy < 36; ke_copy = ke_copy + 1) begin
                    weight_in_frame[oc_copy][ic_copy][ke_copy] = weight_in[oc_copy][ic_copy][ke_copy];
                end
            end
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            active <= 1'b0;
            done_pipe <= 4'b0;
            use_kernel6_q <= 1'b0;
            use_frame_mode_q <= 1'b0;
            stride_cfg_q <= 4'd1;
        end else begin
            if (start) begin
                active <= 1'b1;
                use_kernel6_q <= use_kernel6;
                use_frame_mode_q <= frame_stream_enable && use_kernel6;
                stride_cfg_q <= stride_cfg;
            end else if ((!use_kernel6_q && win_done) ||
                         (use_kernel6_q && !use_frame_mode_q && done_6x6) ||
                         (use_frame_mode_q && frame_done_raw)) begin
                active <= 1'b0;
            end

            if (!use_kernel6_q) begin
                done_pipe <= {done_pipe[2:0], win_done};
            end else begin
                done_pipe <= 4'b0;
            end
        end
    end

    assign done = use_kernel6_q ? (use_frame_mode_q ? frame_done_raw : done_6x6) : done_pipe[3];
    assign valid_out = use_kernel6_q ? (use_frame_mode_q ? valid_out_frame : valid_out_6x6) : valid_out_3x3;
    assign out_x = use_kernel6_q ? (use_frame_mode_q ? out_x_frame : out_x_6x6) : out_x_3x3;
    assign out_y = use_kernel6_q ? (use_frame_mode_q ? out_y_frame : out_y_6x6) : out_y_3x3;

    genvar oc_mux;
    generate
        for (oc_mux = 0; oc_mux < OUT_CHANNELS; oc_mux = oc_mux + 1) begin : gen_conv_out_mux
            assign conv_out[oc_mux] = use_kernel6_q ?
                                      (use_frame_mode_q ? conv_out_frame[oc_mux] : conv_out_6x6[oc_mux]) :
                                      conv_out_3x3[oc_mux];
        end
    endgenerate

    conv_win # (
        .IMG_W(IMG_W),
        .IMG_H(IMG_H),
        .CHANNELS(CHANNELS)
    ) u_conv_win (
        .clk(clk),
        .rst_n(rst_n),
        .enable(active && !use_kernel6_q),
        .image_in(image_in),
        .window_data(window_data),
        .valid_window(valid_window),
        .done(win_done),
        .x_coord(x_coord),
        .y_coord(y_coord)
    );

    conv_mac_core # (
        .IMG_W(IMG_W),
        .IMG_H(IMG_H),
        .CHANNELS(CHANNELS),
        .OUT_CHANNELS(OUT_CHANNELS)
    ) u_conv_mac_core (
        .clk(clk),
        .rst_n(rst_n),
        .valid_window(valid_window),
        .window_data(window_data),
        .x_coord(x_coord),
        .y_coord(y_coord),
        .stride_cfg(stride_cfg_q),
        .weight_in(weight_in_3x3),
        .conv_out(conv_out_3x3),
        .valid_out(valid_out_3x3),
        .x_out(out_x_3x3),
        .y_out(out_y_3x3)
    );

    conv6 # (
        .IMG_W(IMG_W),
        .IMG_H(IMG_H),
        .CHANNELS(CHANNELS),
        .OUT_CHANNELS(OUT_CHANNELS)
    ) u_conv6 (
        .clk(clk),
        .rst_n(rst_n),
        .start(start && use_kernel6 && !frame_stream_enable),
        .image_in(image_in),
        .weight_in(weight_in),
        .conv_out(conv_out_6x6),
        .valid_out(valid_out_6x6),
        .out_x(out_x_6x6),
        .out_y(out_y_6x6),
        .done(done_6x6)
    );

    frame_stream6_window_gen #(
        .FRAME_W(FRAME_W),
        .FRAME_H(FRAME_H),
        .IN_CH(FRAME_IN_CH),
        .KERNEL(6),
        .STRIDE(2),
        .PAD(2)
    ) u_frame_stream6_window_gen (
        .clk(clk),
        .rst_n(rst_n),
        .start(start && frame_stream_enable && use_kernel6),
        .pixel_valid(frame_pixel_valid),
        .pixel_ready(frame_pixel_ready),
        .pixel_in(frame_pixel_in),
        .window_data(frame_window_data),
        .valid_window(frame_valid_window),
        .window_x(frame_window_x),
        .window_y(frame_window_y),
        .done(frame_done_raw)
    );

    conv6_mac_core #(
        .CHANNELS(FRAME_IN_CH),
        .OUT_CHANNELS(FRAME_OUT_CH),
        .KERNEL_ELEMS(36),
        .INPUT_UNSIGNED(1)
    ) u_frame_conv6_mac_core (
        .clk(clk),
        .rst_n(rst_n),
        .window_data(frame_window_data),
        .valid_window(frame_valid_window),
        .x_coord(frame_window_x),
        .y_coord(frame_window_y),
        .weight_in(weight_in_frame),
        .conv_out(conv_out_frame_raw),
        .valid_out(valid_out_frame),
        .x_out(out_x_frame),
        .y_out(out_y_frame)
    );

    genvar oc_frame_mux;
    generate
        for (oc_frame_mux = 0; oc_frame_mux < OUT_CHANNELS; oc_frame_mux = oc_frame_mux + 1) begin : gen_frame_conv_map
            if (oc_frame_mux < FRAME_OUT_CH) begin : gen_frame_conv_valid
                assign conv_out_frame[oc_frame_mux] = conv_out_frame_raw[oc_frame_mux];
            end else begin : gen_frame_conv_zero
                assign conv_out_frame[oc_frame_mux] = 32'sd0;
            end
        end
    endgenerate
endmodule
