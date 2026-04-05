package yolo_fpga_pkg;
    parameter int AXI_ADDR_W = 32;
    parameter int AXI_DATA_W = 512;
    parameter int AXI_STRB_W = AXI_DATA_W / 8;
    parameter int MAX_KERNEL_ELEMS = 36;
    parameter int unsigned DDR_WEIGHT_BASE_ADDR = 32'h0000_0000;
    parameter int unsigned DDR_PARAM_BASE_ADDR  = 32'h0200_0000;
    parameter int unsigned DDR_FMAP_BASE_ADDR   = 32'h1000_0000;

    typedef enum logic [2:0] {
        OP_CONV     = 3'd0,
        OP_C3       = 3'd1,
        OP_SPPF     = 3'd2,
        OP_UPSAMPLE = 3'd3,
        OP_CONCAT   = 3'd4,
        OP_DETECT   = 3'd5,
        OP_ADD      = 3'd6,
        OP_ACT      = 3'd7
    } op_type_t;

    typedef struct packed {
        logic [7:0]  layer_id;
        op_type_t    op_type;
        logic [31:0] src_addr;
        logic [31:0] src1_addr;
        logic [31:0] src2_addr;
        logic [31:0] dst_addr;
        logic [31:0] weight_addr;
        logic [15:0] in_w;
        logic [15:0] in_h;
        logic [15:0] in_ch;
        logic [15:0] out_ch;
        logic [3:0]  kernel;
        logic [3:0]  stride;
        logic [3:0]  pad;
        logic [1:0]  num_inputs;
        logic [7:0]  output_shift;
        logic [7:0]  parent_layer_id;
        logic        is_internal;
        logic        use_residual;
    } layer_desc_t;

    function automatic layer_desc_t default_desc();
        layer_desc_t desc;
        desc = '0;
        desc.kernel = 4'd3;
        desc.stride = 4'd1;
        desc.pad = 4'd1;
        desc.num_inputs = 2'd1;
        desc.output_shift = 8'd8;
        desc.op_type = OP_CONV;
        return desc;
    endfunction

    function automatic logic signed [7:0] sat_shift_to_i8(
        input logic signed [31:0] value,
        input logic [7:0] shift
    );
        logic signed [31:0] shifted;
        begin
            shifted = value >>> shift;
            if (shifted > 32'sd127) begin
                sat_shift_to_i8 = 8'sd127;
            end else if (shifted < -32'sd128) begin
                sat_shift_to_i8 = -8'sd128;
            end else begin
                sat_shift_to_i8 = shifted[7:0];
            end
        end
    endfunction
endpackage
