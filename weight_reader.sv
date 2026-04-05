module weight_reader #(
    parameter ADDR_W = 32,
    parameter DATA_W = 512,
    parameter MAX_IN_CH = 64,
    parameter MAX_OUT_CH = 64,
    parameter KERNEL_ELEMS = 36
)(
    input  wire clk,
    input  wire rst_n,
    input  wire start,
    input  wire load_bank_sel,
    input  wire active_bank_sel,
    input  wire [ADDR_W-1:0] base_addr,
    input  wire [ADDR_W-1:0] param_addr,
    input  wire quant_params_enable,
    input  wire [15:0] in_ch_cfg,
    input  wire [15:0] out_ch_cfg,
    input  wire [3:0]  kernel_cfg,
    output reg  busy,
    output reg  done,
    output reg  rd_cmd_valid,
    input  wire rd_cmd_ready,
    output reg  [ADDR_W-1:0] rd_cmd_addr,
    output reg  [15:0] rd_cmd_beats,
    input  wire rd_data_valid,
    output wire rd_data_ready,
    input  wire [DATA_W-1:0] rd_data,
    input  wire rd_data_last,
    output reg signed [7:0]  weight_tile [0:MAX_OUT_CH-1][0:MAX_IN_CH-1][0:KERNEL_ELEMS-1],
    output reg signed [31:0] bias_tile [0:MAX_OUT_CH-1],
    output reg signed [15:0] requant_m_tile [0:MAX_OUT_CH-1],
    output reg signed [7:0]  requant_n_tile [0:MAX_OUT_CH-1]
);
    localparam int DATA_BYTES = DATA_W / 8;
    localparam int MAX_BURST_BEATS = 256;
    localparam int TOTAL_WEIGHT_BYTES_MAX = MAX_OUT_CH * MAX_IN_CH * KERNEL_ELEMS;
    localparam int LOAD_PHASE_BIAS    = 0;
    localparam int LOAD_PHASE_REQUANT_M = 1;
    localparam int LOAD_PHASE_REQUANT_N = 2;
    localparam int LOAD_PHASE_WEIGHTS = 3;

    reg signed [7:0]  weight_tile_bank0 [0:MAX_OUT_CH-1][0:MAX_IN_CH-1][0:KERNEL_ELEMS-1];
    reg signed [7:0]  weight_tile_bank1 [0:MAX_OUT_CH-1][0:MAX_IN_CH-1][0:KERNEL_ELEMS-1];
    reg signed [31:0] bias_tile_bank0 [0:MAX_OUT_CH-1];
    reg signed [31:0] bias_tile_bank1 [0:MAX_OUT_CH-1];
    reg signed [15:0] requant_m_tile_bank0 [0:MAX_OUT_CH-1];
    reg signed [15:0] requant_m_tile_bank1 [0:MAX_OUT_CH-1];
    reg signed [7:0]  requant_n_tile_bank0 [0:MAX_OUT_CH-1];
    reg signed [7:0]  requant_n_tile_bank1 [0:MAX_OUT_CH-1];

    integer lane;
    integer total_bytes;
    integer bytes_written;
    integer flat_idx;
    integer oc;
    integer ic;
    integer ke;
    integer active_in_ch_q;
    integer active_out_ch_q;
    integer active_kernel_elems_q;
    integer kernel_idx;
    integer current_load_phase_q;
    integer current_phase_payload_bytes_q;
    integer current_phase_addr_offset_q;
    integer byte_idx;
    reg load_bank_sel_q;
    reg quant_params_enable_q;

    function automatic integer resolve_kernel_elems(
        input [3:0] kernel_cfg_f
    );
        begin
            case (kernel_cfg_f)
                4'd1: resolve_kernel_elems = 1;
                4'd6: resolve_kernel_elems = 36;
                default: resolve_kernel_elems = 9;
            endcase
        end
    endfunction

    function automatic integer phase_total_bytes(
        input integer phase_f,
        input integer active_out_ch_f,
        input integer active_in_ch_f,
        input integer active_kernel_elems_f,
        input quant_params_enable_f
    );
        begin
            case (phase_f)
                LOAD_PHASE_BIAS: begin
                    if (quant_params_enable_f) begin
                        phase_total_bytes = active_out_ch_f * 4;
                    end else begin
                        phase_total_bytes = 0;
                    end
                end
                LOAD_PHASE_REQUANT_M: begin
                    if (quant_params_enable_f) begin
                        phase_total_bytes = active_out_ch_f * 2;
                    end else begin
                        phase_total_bytes = 0;
                    end
                end
                LOAD_PHASE_REQUANT_N: begin
                    if (quant_params_enable_f) begin
                        phase_total_bytes = active_out_ch_f;
                    end else begin
                        phase_total_bytes = 0;
                    end
                end
                default: begin
                    phase_total_bytes = active_out_ch_f * active_in_ch_f * active_kernel_elems_f;
                end
            endcase
        end
    endfunction

    function automatic [ADDR_W-1:0] phase_addr(
        input integer phase_f,
        input [ADDR_W-1:0] base_addr_f,
        input [ADDR_W-1:0] param_addr_f,
        input integer active_out_ch_f
    );
        begin
            case (phase_f)
                LOAD_PHASE_BIAS: begin
                    phase_addr = param_addr_f;
                end
                LOAD_PHASE_REQUANT_M: begin
                    phase_addr = param_addr_f + (active_out_ch_f * 4);
                end
                LOAD_PHASE_REQUANT_N: begin
                    phase_addr = param_addr_f + (active_out_ch_f * 4) + (active_out_ch_f * 2);
                end
                default: begin
                    phase_addr = base_addr_f;
                end
            endcase
        end
    endfunction

    function automatic integer addr_offset_bytes(
        input [ADDR_W-1:0] addr_f
    );
        begin
            addr_offset_bytes = addr_f % DATA_BYTES;
        end
    endfunction

    function automatic [ADDR_W-1:0] aligned_addr(
        input [ADDR_W-1:0] addr_f
    );
        begin
            aligned_addr = addr_f - addr_offset_bytes(addr_f);
        end
    endfunction

    function automatic integer limited_burst_beats(
        input integer total_bytes_f
    );
        integer beats_f;
        begin
            beats_f = (total_bytes_f + DATA_BYTES - 1) / DATA_BYTES;
            if (beats_f > MAX_BURST_BEATS) begin
                limited_burst_beats = MAX_BURST_BEATS;
            end else begin
                limited_burst_beats = beats_f;
            end
        end
    endfunction

    assign rd_data_ready = 1'b1;

    always @* begin
        for (oc = 0; oc < MAX_OUT_CH; oc = oc + 1) begin
            if (active_bank_sel) begin
                bias_tile[oc] = bias_tile_bank1[oc];
                requant_m_tile[oc] = requant_m_tile_bank1[oc];
                requant_n_tile[oc] = requant_n_tile_bank1[oc];
            end else begin
                bias_tile[oc] = bias_tile_bank0[oc];
                requant_m_tile[oc] = requant_m_tile_bank0[oc];
                requant_n_tile[oc] = requant_n_tile_bank0[oc];
            end
            for (ic = 0; ic < MAX_IN_CH; ic = ic + 1) begin
                for (ke = 0; ke < KERNEL_ELEMS; ke = ke + 1) begin
                    if (active_bank_sel) begin
                        weight_tile[oc][ic][ke] = weight_tile_bank1[oc][ic][ke];
                    end else begin
                        weight_tile[oc][ic][ke] = weight_tile_bank0[oc][ic][ke];
                    end
                end
            end
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            busy                 <= 1'b0;
            done                 <= 1'b0;
            rd_cmd_valid         <= 1'b0;
            rd_cmd_addr          <= '0;
            rd_cmd_beats         <= '0;
            total_bytes          <= 0;
            bytes_written        <= 0;
            active_in_ch_q       <= 1;
            active_out_ch_q      <= 1;
            active_kernel_elems_q <= 9;
            current_load_phase_q <= LOAD_PHASE_WEIGHTS;
            current_phase_payload_bytes_q <= 0;
            current_phase_addr_offset_q <= 0;
            load_bank_sel_q      <= 1'b0;
            quant_params_enable_q <= 1'b0;
            for (oc = 0; oc < MAX_OUT_CH; oc = oc + 1) begin
                bias_tile_bank0[oc] <= 32'sd0;
                bias_tile_bank1[oc] <= 32'sd0;
                requant_m_tile_bank0[oc] <= 16'sd0;
                requant_m_tile_bank1[oc] <= 16'sd0;
                requant_n_tile_bank0[oc] <= 8'sd0;
                requant_n_tile_bank1[oc] <= 8'sd0;
                for (ic = 0; ic < MAX_IN_CH; ic = ic + 1) begin
                    for (ke = 0; ke < KERNEL_ELEMS; ke = ke + 1) begin
                        weight_tile_bank0[oc][ic][ke] <= 8'sd0;
                        weight_tile_bank1[oc][ic][ke] <= 8'sd0;
                    end
                end
            end
        end else begin
            done <= 1'b0;

            if (start && !busy) begin
                active_in_ch_q       <= (in_ch_cfg > MAX_IN_CH) ? MAX_IN_CH : ((in_ch_cfg == 0) ? 1 : in_ch_cfg);
                active_out_ch_q      <= (out_ch_cfg > MAX_OUT_CH) ? MAX_OUT_CH : ((out_ch_cfg == 0) ? 1 : out_ch_cfg);
                active_kernel_elems_q <= resolve_kernel_elems(kernel_cfg);
                busy                 <= 1'b1;
                bytes_written        <= 0;
                load_bank_sel_q      <= load_bank_sel;
                quant_params_enable_q <= quant_params_enable;
                if (quant_params_enable) begin
                    current_load_phase_q <= LOAD_PHASE_BIAS;
                    current_phase_payload_bytes_q <= phase_total_bytes(
                        LOAD_PHASE_BIAS,
                        (out_ch_cfg > MAX_OUT_CH) ? MAX_OUT_CH : ((out_ch_cfg == 0) ? 1 : out_ch_cfg),
                        (in_ch_cfg > MAX_IN_CH) ? MAX_IN_CH : ((in_ch_cfg == 0) ? 1 : in_ch_cfg),
                        resolve_kernel_elems(kernel_cfg),
                        1'b1
                    );
                    current_phase_addr_offset_q <= addr_offset_bytes(
                        phase_addr(
                            LOAD_PHASE_BIAS,
                            base_addr,
                            param_addr,
                            (out_ch_cfg > MAX_OUT_CH) ? MAX_OUT_CH : ((out_ch_cfg == 0) ? 1 : out_ch_cfg)
                        )
                    );
                    total_bytes          <= phase_total_bytes(
                                                LOAD_PHASE_BIAS,
                                                (out_ch_cfg > MAX_OUT_CH) ? MAX_OUT_CH : ((out_ch_cfg == 0) ? 1 : out_ch_cfg),
                                                (in_ch_cfg > MAX_IN_CH) ? MAX_IN_CH : ((in_ch_cfg == 0) ? 1 : in_ch_cfg),
                                                resolve_kernel_elems(kernel_cfg),
                                                1'b1
                                            ) + addr_offset_bytes(
                                                phase_addr(
                                                    LOAD_PHASE_BIAS,
                                                    base_addr,
                                                    param_addr,
                                                    (out_ch_cfg > MAX_OUT_CH) ? MAX_OUT_CH : ((out_ch_cfg == 0) ? 1 : out_ch_cfg)
                                                )
                                            );
                    rd_cmd_addr         <= aligned_addr(
                                                phase_addr(
                                                    LOAD_PHASE_BIAS,
                                                    base_addr,
                                                    param_addr,
                                                    (out_ch_cfg > MAX_OUT_CH) ? MAX_OUT_CH : ((out_ch_cfg == 0) ? 1 : out_ch_cfg)
                                                )
                                            );
                    rd_cmd_beats        <= limited_burst_beats(phase_total_bytes(
                                                LOAD_PHASE_BIAS,
                                                (out_ch_cfg > MAX_OUT_CH) ? MAX_OUT_CH : ((out_ch_cfg == 0) ? 1 : out_ch_cfg),
                                                (in_ch_cfg > MAX_IN_CH) ? MAX_IN_CH : ((in_ch_cfg == 0) ? 1 : in_ch_cfg),
                                                resolve_kernel_elems(kernel_cfg),
                                                1'b1
                                            ) + addr_offset_bytes(
                                                phase_addr(
                                                    LOAD_PHASE_BIAS,
                                                    base_addr,
                                                    param_addr,
                                                    (out_ch_cfg > MAX_OUT_CH) ? MAX_OUT_CH : ((out_ch_cfg == 0) ? 1 : out_ch_cfg)
                                                )
                                            ));
                end else begin
                    current_load_phase_q <= LOAD_PHASE_WEIGHTS;
                    current_phase_payload_bytes_q <= phase_total_bytes(
                        LOAD_PHASE_WEIGHTS,
                        (out_ch_cfg > MAX_OUT_CH) ? MAX_OUT_CH : ((out_ch_cfg == 0) ? 1 : out_ch_cfg),
                        (in_ch_cfg > MAX_IN_CH) ? MAX_IN_CH : ((in_ch_cfg == 0) ? 1 : in_ch_cfg),
                        resolve_kernel_elems(kernel_cfg),
                        1'b0
                    );
                    current_phase_addr_offset_q <= addr_offset_bytes(base_addr);
                    total_bytes          <= phase_total_bytes(
                                                LOAD_PHASE_WEIGHTS,
                                                (out_ch_cfg > MAX_OUT_CH) ? MAX_OUT_CH : ((out_ch_cfg == 0) ? 1 : out_ch_cfg),
                                                (in_ch_cfg > MAX_IN_CH) ? MAX_IN_CH : ((in_ch_cfg == 0) ? 1 : in_ch_cfg),
                                                resolve_kernel_elems(kernel_cfg),
                                                1'b0
                                            ) + addr_offset_bytes(base_addr);
                    rd_cmd_addr         <= aligned_addr(base_addr);
                    rd_cmd_beats        <= limited_burst_beats(phase_total_bytes(
                                                LOAD_PHASE_WEIGHTS,
                                                (out_ch_cfg > MAX_OUT_CH) ? MAX_OUT_CH : ((out_ch_cfg == 0) ? 1 : out_ch_cfg),
                                                (in_ch_cfg > MAX_IN_CH) ? MAX_IN_CH : ((in_ch_cfg == 0) ? 1 : in_ch_cfg),
                                                resolve_kernel_elems(kernel_cfg),
                                                1'b0
                                            ) + addr_offset_bytes(base_addr));
                end
                rd_cmd_valid <= 1'b1;

                for (oc = 0; oc < MAX_OUT_CH; oc = oc + 1) begin
                    if (load_bank_sel) begin
                        bias_tile_bank1[oc] <= 32'sd0;
                        requant_m_tile_bank1[oc] <= 16'sd0;
                        requant_n_tile_bank1[oc] <= 8'sd0;
                    end else begin
                        bias_tile_bank0[oc] <= 32'sd0;
                        requant_m_tile_bank0[oc] <= 16'sd0;
                        requant_n_tile_bank0[oc] <= 8'sd0;
                    end
                    for (ic = 0; ic < MAX_IN_CH; ic = ic + 1) begin
                        for (ke = 0; ke < KERNEL_ELEMS; ke = ke + 1) begin
                            if (load_bank_sel) begin
                                weight_tile_bank1[oc][ic][ke] <= 8'sd0;
                            end else begin
                                weight_tile_bank0[oc][ic][ke] <= 8'sd0;
                            end
                        end
                    end
                end
            end

            if (rd_cmd_valid && rd_cmd_ready) begin
                rd_cmd_valid <= 1'b0;
            end

            if (busy && rd_data_valid) begin
                for (lane = 0; lane < DATA_BYTES; lane = lane + 1) begin
                    flat_idx = bytes_written + lane - current_phase_addr_offset_q;
                    case (current_load_phase_q)
                        LOAD_PHASE_BIAS: begin
                            if ((flat_idx >= 0) && (flat_idx < current_phase_payload_bytes_q)) begin
                                oc = flat_idx / 4;
                                byte_idx = flat_idx % 4;
                                if (oc < MAX_OUT_CH) begin
                                    if (load_bank_sel_q) begin
                                        bias_tile_bank1[oc][byte_idx*8 +: 8] <= rd_data[lane*8 +: 8];
                                    end else begin
                                        bias_tile_bank0[oc][byte_idx*8 +: 8] <= rd_data[lane*8 +: 8];
                                    end
                                end
                            end
                        end

                        LOAD_PHASE_REQUANT_M: begin
                            if ((flat_idx >= 0) && (flat_idx < current_phase_payload_bytes_q)) begin
                                oc = flat_idx / 2;
                                byte_idx = flat_idx % 2;
                                if (oc < MAX_OUT_CH) begin
                                    if (load_bank_sel_q) begin
                                        requant_m_tile_bank1[oc][byte_idx*8 +: 8] <= rd_data[lane*8 +: 8];
                                    end else begin
                                        requant_m_tile_bank0[oc][byte_idx*8 +: 8] <= rd_data[lane*8 +: 8];
                                    end
                                end
                            end
                        end

                        LOAD_PHASE_REQUANT_N: begin
                            if ((flat_idx >= 0) && (flat_idx < current_phase_payload_bytes_q)) begin
                                oc = flat_idx;
                                if (oc < MAX_OUT_CH) begin
                                    if (load_bank_sel_q) begin
                                        requant_n_tile_bank1[oc] <= rd_data[lane*8 +: 8];
                                    end else begin
                                        requant_n_tile_bank0[oc] <= rd_data[lane*8 +: 8];
                                    end
                                end
                            end
                        end

                        default: begin
                            if ((flat_idx >= 0) && (flat_idx < current_phase_payload_bytes_q) &&
                                (flat_idx < TOTAL_WEIGHT_BYTES_MAX)) begin
                                oc = flat_idx / (active_in_ch_q * active_kernel_elems_q);
                                ic = (flat_idx % (active_in_ch_q * active_kernel_elems_q)) / active_kernel_elems_q;
                                kernel_idx = flat_idx % active_kernel_elems_q;
                                if (active_kernel_elems_q == 1) begin
                                    ke = 4;
                                end else begin
                                    ke = kernel_idx;
                                end
                                if ((oc < MAX_OUT_CH) && (ic < MAX_IN_CH)) begin
                                    if (load_bank_sel_q) begin
                                        weight_tile_bank1[oc][ic][ke] <= rd_data[lane*8 +: 8];
                                    end else begin
                                        weight_tile_bank0[oc][ic][ke] <= rd_data[lane*8 +: 8];
                                    end
                                end
                            end
                        end
                    endcase
                end

                bytes_written <= bytes_written + DATA_BYTES;
                if (rd_data_last || (bytes_written + DATA_BYTES >= total_bytes)) begin
                    if ((bytes_written + DATA_BYTES) < total_bytes) begin
                        rd_cmd_addr  <= rd_cmd_addr + (rd_cmd_beats * DATA_BYTES);
                        rd_cmd_beats <= limited_burst_beats(total_bytes - (bytes_written + DATA_BYTES));
                        rd_cmd_valid <= 1'b1;
                    end else if (quant_params_enable_q && (current_load_phase_q < LOAD_PHASE_WEIGHTS)) begin
                        current_load_phase_q <= current_load_phase_q + 1;
                        bytes_written        <= 0;
                        current_phase_payload_bytes_q <= phase_total_bytes(
                            current_load_phase_q + 1,
                            active_out_ch_q,
                            active_in_ch_q,
                            active_kernel_elems_q,
                            quant_params_enable_q
                        );
                        current_phase_addr_offset_q <= addr_offset_bytes(
                            phase_addr(
                                current_load_phase_q + 1,
                                base_addr,
                                param_addr,
                                active_out_ch_q
                            )
                        );
                        total_bytes          <= phase_total_bytes(
                                                    current_load_phase_q + 1,
                                                    active_out_ch_q,
                                                    active_in_ch_q,
                                                    active_kernel_elems_q,
                                                    quant_params_enable_q
                                                ) + addr_offset_bytes(
                                                    phase_addr(
                                                        current_load_phase_q + 1,
                                                        base_addr,
                                                        param_addr,
                                                        active_out_ch_q
                                                    )
                                                );
                        rd_cmd_addr          <= aligned_addr(
                                                    phase_addr(
                                                        current_load_phase_q + 1,
                                                        base_addr,
                                                        param_addr,
                                                        active_out_ch_q
                                                    )
                                                );
                        rd_cmd_beats         <= limited_burst_beats(phase_total_bytes(
                                                    current_load_phase_q + 1,
                                                    active_out_ch_q,
                                                    active_in_ch_q,
                                                    active_kernel_elems_q,
                                                    quant_params_enable_q
                                                ) + addr_offset_bytes(
                                                    phase_addr(
                                                        current_load_phase_q + 1,
                                                        base_addr,
                                                        param_addr,
                                                        active_out_ch_q
                                                    )
                                                ));
                        rd_cmd_valid         <= 1'b1;
                    end else begin
                        if (load_bank_sel_q) begin
                            $display("[%0t] INFO: weight_reader done bank=%0d quant=%0b base=0x%08h param=0x%08h bias0=%0d m0=%0d n0=%0d w000=%0d w001=%0d w002=%0d",
                                     $realtime,
                                     load_bank_sel_q,
                                     quant_params_enable_q,
                                     base_addr,
                                     param_addr,
                                     $signed(bias_tile_bank1[0]),
                                     $signed(requant_m_tile_bank1[0]),
                                     $signed(requant_n_tile_bank1[0]),
                                     $signed(weight_tile_bank1[0][0][0]),
                                     $signed(weight_tile_bank1[0][0][1]),
                                     $signed(weight_tile_bank1[0][0][2]));
                        end else begin
                            $display("[%0t] INFO: weight_reader done bank=%0d quant=%0b base=0x%08h param=0x%08h bias0=%0d m0=%0d n0=%0d w000=%0d w001=%0d w002=%0d",
                                     $realtime,
                                     load_bank_sel_q,
                                     quant_params_enable_q,
                                     base_addr,
                                     param_addr,
                                     $signed(bias_tile_bank0[0]),
                                     $signed(requant_m_tile_bank0[0]),
                                     $signed(requant_n_tile_bank0[0]),
                                     $signed(weight_tile_bank0[0][0][0]),
                                     $signed(weight_tile_bank0[0][0][1]),
                                     $signed(weight_tile_bank0[0][0][2]));
                        end
                        busy <= 1'b0;
                        done <= 1'b1;
                    end
                end
            end
        end
    end
endmodule
