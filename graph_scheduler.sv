module graph_scheduler #(
`ifdef USE_EXPANDED_EXPORTED_LAYER_ROM
    parameter NUM_LAYERS = 129
`elsif USE_EXPORTED_LAYER_ROM
    parameter NUM_LAYERS = 26
`else
    parameter NUM_LAYERS = 3
`endif
)(
    input  wire clk,
    input  wire rst_n,
    input  wire start,
    output reg  layer_valid,
    input  wire layer_accept,
    output yolo_fpga_pkg::layer_desc_t layer_desc,
    output reg  lookahead_valid,
    output yolo_fpga_pkg::layer_desc_t lookahead_desc,
    output reg  done
);
    import yolo_fpga_pkg::*;

`ifdef USE_EXPANDED_EXPORTED_LAYER_ROM
    localparam int FIRST_LAYER_IDX = 1;
`elsif USE_EXPORTED_LAYER_ROM
    localparam int FIRST_LAYER_IDX = 1;
`else
    localparam int FIRST_LAYER_IDX = 0;
`endif
`ifdef USE_MAIN_FULL_FRAME_FIRST_LAYER
    localparam int LAST_LAYER_IDX = FIRST_LAYER_IDX;
`else
    localparam int LAST_LAYER_IDX = NUM_LAYERS - 1;
`endif

    layer_desc_t layer_rom [0:NUM_LAYERS-1];
    reg [$clog2(NUM_LAYERS):0] layer_idx;
    reg running;
    layer_desc_t layer_desc_r;
    layer_desc_t lookahead_desc_r;

    assign layer_desc = layer_desc_r;
    assign lookahead_desc = lookahead_desc_r;

    initial begin
`ifdef USE_EXPANDED_EXPORTED_LAYER_ROM
`include "export/yolov5s-voc-mpq/expanded_layer_desc_rom.svh"
`elsif USE_EXPORTED_LAYER_ROM
`include "export/yolov5s-voc-mpq/layer_desc_rom.svh"
`else
        layer_rom[0] = default_desc();
        layer_rom[0].layer_id     = 8'd0;
        layer_rom[0].src_addr     = 32'h0000_0000;
        layer_rom[0].dst_addr     = 32'h0000_1000;
        layer_rom[0].weight_addr  = 32'h0000_2000;
        layer_rom[0].in_w         = 16'd8;
        layer_rom[0].in_h         = 16'd8;
        layer_rom[0].in_ch        = 16'd3;
        layer_rom[0].out_ch       = 16'd4;
        layer_rom[0].output_shift = 8'd6;

        layer_rom[1] = default_desc();
        layer_rom[1].layer_id     = 8'd1;
        layer_rom[1].src_addr     = 32'h0000_1000;
        layer_rom[1].dst_addr     = 32'h0000_2000;
        layer_rom[1].weight_addr  = 32'h0000_3000;
        layer_rom[1].in_w         = 16'd8;
        layer_rom[1].in_h         = 16'd8;
        layer_rom[1].in_ch        = 16'd4;
        layer_rom[1].out_ch       = 16'd4;
        layer_rom[1].output_shift = 8'd6;

        layer_rom[2] = default_desc();
        layer_rom[2].layer_id     = 8'd2;
        layer_rom[2].src_addr     = 32'h0000_2000;
        layer_rom[2].dst_addr     = 32'h0000_4000;
        layer_rom[2].weight_addr  = 32'h0000_5000;
        layer_rom[2].in_w         = 16'd8;
        layer_rom[2].in_h         = 16'd8;
        layer_rom[2].in_ch        = 16'd4;
        layer_rom[2].out_ch       = 16'd8;
        layer_rom[2].output_shift = 8'd7;
`endif
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            layer_idx    <= '0;
            layer_valid  <= 1'b0;
            lookahead_valid  <= 1'b0;
            done         <= 1'b0;
            running      <= 1'b0;
            layer_desc_r <= default_desc();
            lookahead_desc_r <= default_desc();
        end else begin
            done <= 1'b0;

            if (start && !running) begin
                running      <= 1'b1;
                layer_idx    <= FIRST_LAYER_IDX;
                layer_desc_r <= layer_rom[FIRST_LAYER_IDX];
                if (FIRST_LAYER_IDX < LAST_LAYER_IDX) begin
                    lookahead_valid  <= 1'b1;
                    lookahead_desc_r <= layer_rom[FIRST_LAYER_IDX + 1];
                end else begin
                    lookahead_valid  <= 1'b0;
                    lookahead_desc_r <= default_desc();
                end
                layer_valid  <= 1'b1;
            end

            if (layer_valid && layer_accept) begin
                if (layer_idx == LAST_LAYER_IDX) begin
                    layer_valid <= 1'b0;
                    lookahead_valid <= 1'b0;
                    running     <= 1'b0;
                    done        <= 1'b1;
                end else begin
                    layer_idx    <= layer_idx + 1'b1;
                    layer_desc_r <= layer_rom[layer_idx + 1'b1];
                    if ((layer_idx + 1'b1) < LAST_LAYER_IDX) begin
                        lookahead_valid  <= 1'b1;
                        lookahead_desc_r <= layer_rom[layer_idx + 2'b10];
                    end else begin
                        lookahead_valid  <= 1'b0;
                        lookahead_desc_r <= default_desc();
                    end
                    layer_valid  <= 1'b1;
                end
            end
        end
    end
endmodule
