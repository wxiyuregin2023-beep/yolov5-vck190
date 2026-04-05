`timescale 1ns / 1ps

module tb_vck190_yolov5;
    import yolo_fpga_pkg::*;

    localparam time PL_CLK_PERIOD    = 5ns;
    localparam time RESET_HOLD_TIME  = 1us;
    localparam time DDR_BOOT_TIME    = 300ns;
`ifdef USE_MAIN_FULL_FRAME_FIRST_LAYER
    localparam time SIM_TIMEOUT_TIME = 20ms;
    localparam time WATCHDOG_INTERVAL = 5us;
    localparam int POST_DONE_DRAIN_CYCLES = 2000;
`else
    localparam time SIM_TIMEOUT_TIME = 2ms;
    localparam time WATCHDOG_INTERVAL = 100us;
`endif
    localparam int AXI_BEAT_BYTES    = AXI_DATA_W / 8;
    localparam [2:0] PRELOAD_AWSIZE  = $clog2(AXI_BEAT_BYTES);
    localparam int INPUT_TILE_CH     = 3;
    localparam int INPUT_TILE_W      = 16;
    localparam int INPUT_TILE_H      = 16;
    localparam string REPO_ROOT_PATH = "c:/Users/LOCC/Desktop/yolov5";
`ifdef USE_MAIN_FULL_FRAME_FIRST_LAYER
    localparam string FMAP_INPUT_MEM_PATH =
        "fpga/rtl_compare_inputs/bus_640/input_frame_u8_nchw.mem";
    localparam string FIRST_LAYER_FULL_FRAME_RTL_DUMP_PATH =
        "c:/Users/LOCC/Desktop/yolov5/fpga/project/project.sim/sim_1/behav/xsim/conv_00_q_nchw_int8.txt";
    localparam int FIRST_LAYER_OUT_W = 320;
    localparam int FIRST_LAYER_OUT_H = 320;
    localparam int FIRST_LAYER_OUT_CH = 32;
    localparam int FIRST_LAYER_TOTAL_OUT_BYTES = FIRST_LAYER_OUT_W * FIRST_LAYER_OUT_H * FIRST_LAYER_OUT_CH;
`else
    localparam string BUS_TILE00_MEM_PATH =
        "fpga/rtl_compare_inputs/bus_640/input_tiles/tile_y000_x000.mem";
`endif
    localparam string FIRST_LAYER_RTL_DUMP_PATH =
        "c:/Users/LOCC/Desktop/yolov5/fpga/project/cmdline_xsim/first_layer_rtl_dump.txt";
    localparam string SECOND_LAYER_INPUT_DUMP_PATH =
        "c:/Users/LOCC/Desktop/yolov5/fpga/project/cmdline_xsim/second_layer_input_dump.txt";
    localparam string SECOND_LAYER_RTL_DUMP_PATH =
        "c:/Users/LOCC/Desktop/yolov5/fpga/project/cmdline_xsim/second_layer_rtl_dump.txt";
    localparam int MON_MAX_IN_CH     = 64;
    localparam int MON_MAX_OUT_CH    = 64;
    localparam int MON_KERNEL_ELEMS  = MAX_KERNEL_ELEMS;
`ifdef USE_MAIN_FULL_FRAME_FIRST_LAYER
    localparam int TARGET_LAYER_ID   = 1;
`elsif USE_EXPANDED_EXPORTED_LAYER_ROM
    localparam int TARGET_LAYER_ID   = 14;
`else
    localparam int TARGET_LAYER_ID   = 2;
`endif
    localparam int TARGET_VERBOSE_FLOOR = (TARGET_LAYER_ID > 2) ? (TARGET_LAYER_ID - 2) : 1;

    reg start;
    reg pl_clk0;
    reg pl_resetn0;
    reg preload_done;
    reg preload_active;
    wire done;

    wire ddr4_dimm1_act_n;
    wire [16:0] ddr4_dimm1_adr;
    wire [1:0] ddr4_dimm1_ba;
    wire [1:0] ddr4_dimm1_bg;
    wire ddr4_dimm1_ck_c;
    wire ddr4_dimm1_ck_t;
    wire ddr4_dimm1_cke;
    wire ddr4_dimm1_cs_n;
    wire [7:0] ddr4_dimm1_dm_n;
    wire [63:0] ddr4_dimm1_dq;
    wire [7:0] ddr4_dimm1_dqs_c;
    wire [7:0] ddr4_dimm1_dqs_t;
    wire ddr4_dimm1_odt;
    wire ddr4_dimm1_reset_n;
    wire ddr_obs_act_n;
    wire [16:0] ddr_obs_adr;
    wire [1:0] ddr_obs_ba;
    wire [1:0] ddr_obs_bg;
    wire ddr_obs_ck_c;
    wire ddr_obs_ck_t;
    wire ddr_obs_cke;
    wire ddr_obs_cs_n;
    wire ddr_obs_odt;
    wire ddr_obs_reset_n;
    wire [7:0] ddr_obs_dm_n;
    wire [63:0] ddr_obs_dq;
    wire [7:0] ddr_obs_dqs_c;
    wire [7:0] ddr_obs_dqs_t;

    integer wgt_read_cmds;
    integer fmap_read_cmds;
    integer fmap_write_cmds;
    integer fmap_write_resps;
    integer ddr_ck_edges;
    integer ddr_cmd_events;
    integer ddr_data_events;
    integer preload_files_loaded;
    integer preload_bytes_staged;
    integer preload_beats_staged;
    integer preload_beats_written;
    integer weight_nonzero_count;
    integer scheduler_accept_count;
    integer layer2_conv_valid_count;
    integer x;
    reg ddr_monitor_enable;
    reg weight_check_done;
    reg target_layer_store_seen;
    reg [7:0] active_store_layer_id;
    reg active_store_layer_valid;
    reg [7:0] pending_load_layer_id;
    reg pending_load_layer_valid;
    reg pending_load_bank_sel;
    reg seen_fmap_load_done;
    reg seen_weight_done;
    reg seen_conv_done;
    reg seen_fmap_store_done;
    reg seen_scheduler_done;
    reg seen_accelerator_done;
    reg seen_done;
    reg seen_layer1_first_conv_valid;
    reg seen_layer1_first_pixel_handshake;
    reg seen_layer1_first_window_valid;
    reg seen_layer1_first_write_beat;
    reg first_layer_dump_done;
    reg second_layer_input_dump_done;
    integer progress_event_count;
    time last_progress_time;
    logic [AXI_DATA_W-1:0] preload_beat_data [longint unsigned];
    logic [AXI_STRB_W-1:0] preload_beat_strb [longint unsigned];
`ifdef USE_MAIN_FULL_FRAME_FIRST_LAYER
    reg signed [7:0] first_layer_stream_bytes [0:FIRST_LAYER_TOTAL_OUT_BYTES-1];
    integer first_layer_stream_bytes_captured;
    integer first_layer_write_beats_seen;
`endif

    function automatic int signed sign_extend_value(
        input int unsigned raw_value,
        input int elem_bits
    );
        int unsigned mask;
        int signed signed_value;
        begin
            if (elem_bits >= 32) begin
                sign_extend_value = $signed(raw_value);
            end else begin
                mask = (1 << elem_bits) - 1;
                signed_value = raw_value & mask;
                if ((raw_value & (1 << (elem_bits - 1))) != 0) begin
                    signed_value = signed_value | $signed(~mask);
                end
                sign_extend_value = signed_value;
            end
        end
    endfunction

    task automatic stage_preload_byte(
        input int unsigned byte_addr,
        input logic [7:0] byte_value
    );
        longint unsigned beat_addr;
        int lane;
        begin
            beat_addr = byte_addr & ~(AXI_BEAT_BYTES - 1);
            lane = byte_addr % AXI_BEAT_BYTES;

            if (!preload_beat_data.exists(beat_addr)) begin
                preload_beat_data[beat_addr] = '0;
                preload_beat_strb[beat_addr] = '0;
                preload_beats_staged = preload_beats_staged + 1;
            end

            preload_beat_data[beat_addr][lane*8 +: 8] = byte_value;
            preload_beat_strb[beat_addr][lane] = 1'b1;
            preload_bytes_staged = preload_bytes_staged + 1;
        end
    endtask

    task automatic load_mem_bytes_signed(
        input string file_path,
        input int unsigned base_addr,
        input int elem_bits
    );
        integer fd;
        integer line_status;
        integer element_idx;
        integer search_level;
        int unsigned raw_value;
        int signed signed_value;
        string line;
        string resolved_path;
        string prefix;
        begin
            fd = 0;
            resolved_path = {REPO_ROOT_PATH, "/", file_path};
            prefix = "";
            fd = $fopen(resolved_path, "r");
            for (search_level = 0; (search_level <= 8) && (fd == 0); search_level = search_level + 1) begin
                if (search_level == 0) begin
                    resolved_path = file_path;
                end else begin
                    prefix = {prefix, "../"};
                    resolved_path = {prefix, file_path};
                end
                fd = $fopen(resolved_path, "r");
            end

            if (fd == 0) begin
                $fatal(1, "Failed to open preload file: %s", file_path);
            end

            preload_files_loaded = preload_files_loaded + 1;
            element_idx = 0;
            while (!$feof(fd)) begin
                line = "";
                line_status = $fgets(line, fd);
                if (line_status == 0) begin
                    continue;
                end

                if ($sscanf(line, "%h", raw_value) == 1) begin
                    case (elem_bits)
                        4, 8: begin
                            signed_value = sign_extend_value(raw_value, elem_bits);
                            stage_preload_byte(DDR_WEIGHT_BASE_ADDR + base_addr + element_idx,
                                               signed_value[7:0]);
                            element_idx = element_idx + 1;
                        end

                        16: begin
                            stage_preload_byte(DDR_WEIGHT_BASE_ADDR + base_addr + (element_idx * 2),
                                               raw_value[7:0]);
                            stage_preload_byte(DDR_WEIGHT_BASE_ADDR + base_addr + (element_idx * 2) + 1,
                                               raw_value[15:8]);
                            element_idx = element_idx + 1;
                        end

                        32: begin
                            stage_preload_byte(DDR_WEIGHT_BASE_ADDR + base_addr + (element_idx * 4),
                                               raw_value[7:0]);
                            stage_preload_byte(DDR_WEIGHT_BASE_ADDR + base_addr + (element_idx * 4) + 1,
                                               raw_value[15:8]);
                            stage_preload_byte(DDR_WEIGHT_BASE_ADDR + base_addr + (element_idx * 4) + 2,
                                               raw_value[23:16]);
                            stage_preload_byte(DDR_WEIGHT_BASE_ADDR + base_addr + (element_idx * 4) + 3,
                                               raw_value[31:24]);
                            element_idx = element_idx + 1;
                        end

                        default: begin
                            $fatal(1, "Unsupported preload element width %0d for file %s",
                                   elem_bits, file_path);
                        end
                    endcase
                end
            end
            $fclose(fd);
        end
    endtask

    task automatic load_mem_bytes_u8(
        input string file_path,
        input int unsigned base_addr
    );
        integer fd;
        integer line_status;
        integer byte_idx;
        integer search_level;
        int unsigned raw_value;
        string line;
        string resolved_path;
        string prefix;
        begin
            fd = 0;
            resolved_path = {REPO_ROOT_PATH, "/", file_path};
            prefix = "";
            fd = $fopen(resolved_path, "r");
            for (search_level = 0; (search_level <= 8) && (fd == 0); search_level = search_level + 1) begin
                if (search_level == 0) begin
                    resolved_path = file_path;
                end else begin
                    prefix = {prefix, "../"};
                    resolved_path = {prefix, file_path};
                end
                fd = $fopen(resolved_path, "r");
            end

            if (fd == 0) begin
                $fatal(1, "Failed to open fmap preload file: %s", file_path);
            end

            preload_files_loaded = preload_files_loaded + 1;
            byte_idx = 0;
            while (!$feof(fd)) begin
                line = "";
                line_status = $fgets(line, fd);
                if (line_status == 0) begin
                    continue;
                end

                if ($sscanf(line, "%h", raw_value) == 1) begin
                    stage_preload_byte(base_addr + byte_idx, raw_value[7:0]);
                    byte_idx = byte_idx + 1;
                end
            end
            $fclose(fd);
        end
    endtask

    task axi_preload_write_burst(
        input longint unsigned start_addr,
        input int burst_beats
    );
        longint unsigned beat_addr;
        logic [AXI_DATA_W-1:0] beat_data;
        logic [AXI_STRB_W-1:0] beat_strb;
        int beat_idx;
        int wait_cycles;
        begin
            if (preload_beats_written < 4) begin
                $display("[%0t] INFO: preload burst start addr=0x%016h beats=%0d",
                         $realtime, start_addr, burst_beats);
            end
            force dut.vck190_yolov5_top_i.fmap_wr_cmd_addr   = start_addr[31:0];
            force dut.vck190_yolov5_top_i.fmap_wr_cmd_beats  = burst_beats[15:0];
            force dut.vck190_yolov5_top_i.fmap_wr_cmd_valid  = 1'b1;
            force dut.vck190_yolov5_top_i.fmap_wr_data       = '0;
            force dut.vck190_yolov5_top_i.fmap_wr_strb       = '0;
            force dut.vck190_yolov5_top_i.fmap_wr_data_last  = 1'b0;
            force dut.vck190_yolov5_top_i.fmap_wr_data_valid = 1'b0;

            wait_cycles = 0;
            while (1) begin
                @(posedge pl_clk0);
                wait_cycles = wait_cycles + 1;
                if ((dut.vck190_yolov5_top_i.fmap_wr_axi_awvalid === 1'b1) &&
                    (dut.vck190_yolov5_top_i.fmap_wr_axi_awready === 1'b1)) begin
                    if (preload_beats_written < 4) begin
                        $display("[%0t] INFO: preload burst AW handshake addr=0x%016h len=%0d",
                                 $realtime,
                                 dut.vck190_yolov5_top_i.fmap_wr_axi_awaddr,
                                 dut.vck190_yolov5_top_i.fmap_wr_axi_awlen + 1);
                    end
                    break;
                end
                if (wait_cycles > 20000) begin
                    $fatal(1, "[%0t] ERROR: preload burst timed out waiting for AW. addr=0x%016h awvalid=%0b awready=%0b",
                           $realtime,
                           start_addr,
                           dut.vck190_yolov5_top_i.fmap_wr_axi_awvalid,
                           dut.vck190_yolov5_top_i.fmap_wr_axi_awready);
                end
            end
            @(posedge pl_clk0);
            force dut.vck190_yolov5_top_i.fmap_wr_cmd_valid = 1'b0;

            for (beat_idx = 0; beat_idx < burst_beats; beat_idx = beat_idx + 1) begin
                beat_addr = start_addr + (beat_idx * AXI_BEAT_BYTES);
                beat_data = preload_beat_data[beat_addr];
                beat_strb = preload_beat_strb[beat_addr];
                force dut.vck190_yolov5_top_i.fmap_wr_data       = beat_data;
                force dut.vck190_yolov5_top_i.fmap_wr_strb       = beat_strb;
                force dut.vck190_yolov5_top_i.fmap_wr_data_last  = (beat_idx == burst_beats - 1);
                force dut.vck190_yolov5_top_i.fmap_wr_data_valid = 1'b1;

                wait_cycles = 0;
                while (1) begin
                    @(posedge pl_clk0);
                    wait_cycles = wait_cycles + 1;
                    if ((dut.vck190_yolov5_top_i.fmap_wr_axi_wvalid === 1'b1) &&
                        (dut.vck190_yolov5_top_i.fmap_wr_axi_wready === 1'b1)) begin
                        if (preload_beats_written < 4) begin
                            $display("[%0t] INFO: preload burst W handshake addr=0x%016h beat=%0d/%0d",
                                     $realtime, beat_addr, beat_idx + 1, burst_beats);
                        end
                        break;
                    end
                    if (wait_cycles > 20000) begin
                        $fatal(1, "[%0t] ERROR: preload burst timed out waiting for W. addr=0x%016h beat=%0d/%0d wvalid=%0b wready=%0b data_ready=%0b",
                               $realtime,
                               beat_addr,
                               beat_idx + 1,
                               burst_beats,
                               dut.vck190_yolov5_top_i.fmap_wr_axi_wvalid,
                               dut.vck190_yolov5_top_i.fmap_wr_axi_wready,
                               dut.vck190_yolov5_top_i.fmap_wr_data_ready);
                    end
                end
                @(posedge pl_clk0);
                force dut.vck190_yolov5_top_i.fmap_wr_data_valid = 1'b0;
                preload_beats_written = preload_beats_written + 1;
                if (((preload_beats_written % 1024) == 0) ||
                    (preload_beats_written == preload_beats_staged)) begin
                    $display("[%0t] INFO: preload progress beats=%0d/%0d addr=0x%016h",
                             $realtime,
                             preload_beats_written,
                             preload_beats_staged,
                             beat_addr);
                end
            end

            wait_cycles = 0;
            while (1) begin
                @(posedge pl_clk0);
                wait_cycles = wait_cycles + 1;
                if ((dut.vck190_yolov5_top_i.fmap_wr_axi_bvalid === 1'b1) &&
                    (dut.vck190_yolov5_top_i.fmap_wr_axi_bready === 1'b1)) begin
                    if (preload_beats_written <= 4) begin
                        $display("[%0t] INFO: preload burst done addr=0x%016h beats=%0d",
                                 $realtime, start_addr, burst_beats);
                    end
                    break;
                end
                if (wait_cycles > 20000) begin
                    $fatal(1, "[%0t] ERROR: preload burst timed out waiting for B. addr=0x%016h bvalid=%0b bready=%0b",
                           $realtime,
                           start_addr,
                           dut.vck190_yolov5_top_i.fmap_wr_axi_bvalid,
                           dut.vck190_yolov5_top_i.fmap_wr_axi_bready);
                end
            end

            repeat (2) @(posedge pl_clk0);

            release dut.vck190_yolov5_top_i.fmap_wr_cmd_addr;
            release dut.vck190_yolov5_top_i.fmap_wr_cmd_beats;
            release dut.vck190_yolov5_top_i.fmap_wr_cmd_valid;
            release dut.vck190_yolov5_top_i.fmap_wr_data;
            release dut.vck190_yolov5_top_i.fmap_wr_strb;
            release dut.vck190_yolov5_top_i.fmap_wr_data_last;
            release dut.vck190_yolov5_top_i.fmap_wr_data_valid;
        end
    endtask

    task automatic preload_ddr_contents;
        longint unsigned beat_addr;
        longint unsigned next_addr;
        longint unsigned probe_addr;
        bit has_beat;
        bit has_next;
        int burst_beats;
        begin
            preload_files_loaded = 0;
            preload_bytes_staged = 0;
            preload_beats_staged = 0;
`ifdef USE_MAIN_FULL_FRAME_FIRST_LAYER
            load_mem_bytes_u8(FMAP_INPUT_MEM_PATH, DDR_FMAP_BASE_ADDR);
`else
            load_mem_bytes_u8(BUS_TILE00_MEM_PATH, DDR_FMAP_BASE_ADDR);
`endif
`ifdef USE_EXPANDED_EXPORTED_LAYER_ROM
`ifdef USE_MAIN_FULL_FRAME_FIRST_LAYER
            // The top-level full-frame layer-1 behavioral run only needs the
            // input frame plus model.1 parameters in DDR.
            load_mem_bytes_signed("fpga/export/yolov5s-voc-mpq/weights/model_1_conv_weights.mem",
                                  32'h00000000,
                                  8);
            load_mem_bytes_signed("fpga/export/yolov5s-voc-mpq/params/model_1_conv_bias_int32.mem",
                                  32'h02000000,
                                  32);
            load_mem_bytes_signed("fpga/export/yolov5s-voc-mpq/params/model_1_conv_requant_m.mem",
                                  32'h02000080,
                                  16);
            load_mem_bytes_signed("fpga/export/yolov5s-voc-mpq/params/model_1_conv_requant_n.mem",
                                  32'h020000c0,
                                  8);
`else
            // Keep expanded-ROM verification focused on model.3 so command-line
            // simulation reaches the first C3 block without preloading the
            // entire exported model image.
            load_mem_bytes_signed("fpga/export/yolov5s-voc-mpq/weights/model_1_conv_weights.mem",
                                  32'h00000000,
                                  8);
            load_mem_bytes_signed("fpga/export/yolov5s-voc-mpq/params/model_1_conv_bias_int32.mem",
                                  32'h02000000,
                                  32);
            load_mem_bytes_signed("fpga/export/yolov5s-voc-mpq/params/model_1_conv_requant_m.mem",
                                  32'h02000080,
                                  16);
            load_mem_bytes_signed("fpga/export/yolov5s-voc-mpq/params/model_1_conv_requant_n.mem",
                                  32'h020000c0,
                                  8);
            load_mem_bytes_signed("fpga/export/yolov5s-voc-mpq/weights/model_2_conv_weights.mem",
                                  32'h00000d80,
                                  4);
            load_mem_bytes_signed("fpga/export/yolov5s-voc-mpq/params/model_2_conv_bias_int32.mem",
                                  32'h020000e0,
                                  32);
            load_mem_bytes_signed("fpga/export/yolov5s-voc-mpq/params/model_2_conv_requant_m.mem",
                                  32'h020001e0,
                                  16);
            load_mem_bytes_signed("fpga/export/yolov5s-voc-mpq/params/model_2_conv_requant_n.mem",
                                  32'h02000260,
                                  8);
            load_mem_bytes_signed("fpga/export/yolov5s-voc-mpq/weights/model_3_cv1_conv_weights.mem",
                                  32'h00003180,
                                  4);
            load_mem_bytes_signed("fpga/export/yolov5s-voc-mpq/weights/model_3_cv2_conv_weights.mem",
                                  32'h00003580,
                                  4);
            load_mem_bytes_signed("fpga/export/yolov5s-voc-mpq/weights/model_3_cv3_conv_weights.mem",
                                  32'h00003980,
                                  4);
            load_mem_bytes_signed("fpga/export/yolov5s-voc-mpq/weights/model_3_m_0_cv1_conv_weights.mem",
                                  32'h00004180,
                                  4);
            load_mem_bytes_signed("fpga/export/yolov5s-voc-mpq/weights/model_3_m_0_cv2_conv_weights.mem",
                                  32'h00004380,
                                  4);
`endif
`elsif FULL_EXPORTED_DDR_PRELOAD
`include "export/yolov5s-voc-mpq/tb_ddr_load_mem.svh"
`else
            // Keep the default smoke test focused on layer 1 so DDR preload
            // finishes quickly while still validating exported-ROM addressing.
            load_mem_bytes_signed("fpga/export/yolov5s-voc-mpq/weights/model_1_conv_weights.mem",
                                  32'h00000000,
                                  8);
            load_mem_bytes_signed("fpga/export/yolov5s-voc-mpq/params/model_1_conv_bias_int32.mem",
                                  32'h02000000,
                                  32);
            load_mem_bytes_signed("fpga/export/yolov5s-voc-mpq/params/model_1_conv_requant_m.mem",
                                  32'h02000080,
                                  16);
            load_mem_bytes_signed("fpga/export/yolov5s-voc-mpq/params/model_1_conv_requant_n.mem",
                                  32'h020000c0,
                                  8);
            load_mem_bytes_signed("fpga/export/yolov5s-voc-mpq/weights/model_2_conv_weights.mem",
                                  32'h00000d80,
                                  4);
            load_mem_bytes_signed("fpga/export/yolov5s-voc-mpq/params/model_2_conv_bias_int32.mem",
                                  32'h020000e0,
                                  32);
            load_mem_bytes_signed("fpga/export/yolov5s-voc-mpq/params/model_2_conv_requant_m.mem",
                                  32'h020001e0,
                                  16);
            load_mem_bytes_signed("fpga/export/yolov5s-voc-mpq/params/model_2_conv_requant_n.mem",
                                  32'h02000260,
                                  8);
`endif

            has_beat = preload_beat_data.first(beat_addr);
            while (has_beat) begin
                burst_beats = 1;
                probe_addr = beat_addr;
                has_next = preload_beat_data.next(probe_addr);
                while (has_next &&
                       (probe_addr == (beat_addr + (burst_beats * AXI_BEAT_BYTES))) &&
                       (burst_beats < 256)) begin
                    burst_beats = burst_beats + 1;
                    has_next = preload_beat_data.next(probe_addr);
                end

                axi_preload_write_burst(beat_addr, burst_beats);

                next_addr = beat_addr;
                has_beat = 1'b1;
                repeat (burst_beats) begin
                    has_beat = preload_beat_data.next(next_addr);
                end
                beat_addr = next_addr;
            end

            $display("[%0t] INFO: DDR preload completed. files=%0d bytes=%0d beats=%0d fmap_base=0x%08h weight_base=0x%08h",
                     $realtime,
                     preload_files_loaded,
                     preload_bytes_staged,
                     preload_beats_staged,
                     DDR_FMAP_BASE_ADDR,
                     DDR_WEIGHT_BASE_ADDR);
        end
    endtask

    task automatic report_weight_tile_snapshot;
        integer oc;
        integer ic;
        integer ke;
        begin
            weight_nonzero_count = 0;
            for (oc = 0; oc < MON_MAX_OUT_CH; oc = oc + 1) begin
                for (ic = 0; ic < MON_MAX_IN_CH; ic = ic + 1) begin
                    for (ke = 0; ke < MON_KERNEL_ELEMS; ke = ke + 1) begin
                        if (dut.vck190_yolov5_top_i.weight_tile[oc][ic][ke] !== 8'sd0) begin
                            weight_nonzero_count = weight_nonzero_count + 1;
                        end
                    end
                end
            end

            $display("[%0t] INFO: weight_tile snapshot nonzero_count=%0d first_row={%0d,%0d,%0d,%0d,%0d,%0d,%0d,%0d,%0d}",
                     $realtime,
                     weight_nonzero_count,
                     $signed(dut.vck190_yolov5_top_i.weight_tile[0][0][0]),
                     $signed(dut.vck190_yolov5_top_i.weight_tile[0][0][1]),
                     $signed(dut.vck190_yolov5_top_i.weight_tile[0][0][2]),
                     $signed(dut.vck190_yolov5_top_i.weight_tile[0][0][3]),
                     $signed(dut.vck190_yolov5_top_i.weight_tile[0][0][4]),
                     $signed(dut.vck190_yolov5_top_i.weight_tile[0][0][5]),
                     $signed(dut.vck190_yolov5_top_i.weight_tile[0][0][6]),
                     $signed(dut.vck190_yolov5_top_i.weight_tile[0][0][7]),
                     $signed(dut.vck190_yolov5_top_i.weight_tile[0][0][8]));

            if (weight_nonzero_count == 0) begin
                $fatal(1, "[%0t] ERROR: weight_tile stayed all zero after weight_done.",
                       $realtime);
            end
        end
    endtask

    task automatic dump_first_layer_output_tile;
        integer fd;
        integer oc;
        integer y_idx;
        integer x_idx;
        begin
            fd = $fopen(FIRST_LAYER_RTL_DUMP_PATH, "w");
            if (fd == 0) begin
                $fatal(1, "[%0t] ERROR: failed to open first-layer dump file: %s",
                       $realtime, FIRST_LAYER_RTL_DUMP_PATH);
            end

            for (oc = 0; oc < 32; oc = oc + 1) begin
                for (y_idx = 0; y_idx < INPUT_TILE_H; y_idx = y_idx + 1) begin
                    for (x_idx = 0; x_idx < INPUT_TILE_W; x_idx = x_idx + 1) begin
                        $fdisplay(fd, "%0d",
                                  $signed(dut.vck190_yolov5_top_i.u_feature_map_pool.output_tile[oc][y_idx][x_idx]));
                    end
                end
            end
            $fclose(fd);
            $display("[%0t] INFO: dumped first-layer RTL output to %s",
                     $realtime, FIRST_LAYER_RTL_DUMP_PATH);
        end
    endtask

`ifdef USE_MAIN_FULL_FRAME_FIRST_LAYER
    task automatic dump_first_layer_output_frame;
        integer fd;
        integer oc;
        integer y_idx;
        integer x_idx;
        integer sample_idx;
        integer flat_idx;
        begin
            if (first_layer_stream_bytes_captured != FIRST_LAYER_TOTAL_OUT_BYTES) begin
                $fatal(1, "[%0t] ERROR: first-layer full-frame capture incomplete. expected=%0d got=%0d",
                       $realtime, FIRST_LAYER_TOTAL_OUT_BYTES, first_layer_stream_bytes_captured);
            end

            fd = $fopen(FIRST_LAYER_FULL_FRAME_RTL_DUMP_PATH, "w");
            if (fd == 0) begin
                $fatal(1, "[%0t] ERROR: failed to open first-layer full-frame dump file: %s",
                       $realtime, FIRST_LAYER_FULL_FRAME_RTL_DUMP_PATH);
            end

            for (oc = 0; oc < FIRST_LAYER_OUT_CH; oc = oc + 1) begin
                for (y_idx = 0; y_idx < FIRST_LAYER_OUT_H; y_idx = y_idx + 1) begin
                    for (x_idx = 0; x_idx < FIRST_LAYER_OUT_W; x_idx = x_idx + 1) begin
                        sample_idx = (y_idx * FIRST_LAYER_OUT_W) + x_idx;
                        flat_idx = (sample_idx * FIRST_LAYER_OUT_CH) + oc;
                        $fdisplay(fd, "%0d", $signed(first_layer_stream_bytes[flat_idx]));
                    end
                end
            end
            $fclose(fd);
            $display("[%0t] INFO: dumped first-layer full-frame RTL output to %s",
                     $realtime, FIRST_LAYER_FULL_FRAME_RTL_DUMP_PATH);
        end
    endtask
`endif

    task automatic dump_loaded_input_tile(
        input string dump_path,
        input bit bank_sel,
        input integer channels
    );
        integer fd;
        integer ch_idx;
        integer y_idx;
        integer x_idx;
        begin
            fd = $fopen(dump_path, "w");
            if (fd == 0) begin
                $fatal(1, "[%0t] ERROR: failed to open input dump file: %s",
                       $realtime, dump_path);
            end

            for (ch_idx = 0; ch_idx < channels; ch_idx = ch_idx + 1) begin
                for (y_idx = 0; y_idx < INPUT_TILE_H; y_idx = y_idx + 1) begin
                    for (x_idx = 0; x_idx < INPUT_TILE_W; x_idx = x_idx + 1) begin
                        if (bank_sel) begin
                            $fdisplay(fd, "%0d",
                                      $signed(dut.vck190_yolov5_top_i.u_feature_map_pool.image_tile_bank1[ch_idx][y_idx][x_idx]));
                        end else begin
                            $fdisplay(fd, "%0d",
                                      $signed(dut.vck190_yolov5_top_i.u_feature_map_pool.image_tile_bank0[ch_idx][y_idx][x_idx]));
                        end
                    end
                end
            end
            $fclose(fd);
            $display("[%0t] INFO: dumped loaded input tile to %s (bank=%0d channels=%0d)",
                     $realtime, dump_path, bank_sel, channels);
        end
    endtask

    task automatic dump_second_layer_output_tile;
        integer fd;
        integer oc;
        integer y_idx;
        integer x_idx;
        begin
            fd = $fopen(SECOND_LAYER_RTL_DUMP_PATH, "w");
            if (fd == 0) begin
                $fatal(1, "[%0t] ERROR: failed to open second-layer dump file: %s",
                       $realtime, SECOND_LAYER_RTL_DUMP_PATH);
            end

            for (oc = 0; oc < 64; oc = oc + 1) begin
                for (y_idx = 0; y_idx < INPUT_TILE_H; y_idx = y_idx + 1) begin
                    for (x_idx = 0; x_idx < INPUT_TILE_W; x_idx = x_idx + 1) begin
                        $fdisplay(fd, "%0d",
                                  $signed(dut.vck190_yolov5_top_i.u_feature_map_pool.output_tile[oc][y_idx][x_idx]));
                    end
                end
            end
            $fclose(fd);
            $display("[%0t] INFO: dumped second-layer RTL output to %s",
                     $realtime, SECOND_LAYER_RTL_DUMP_PATH);
        end
    endtask

    task automatic report_progress_snapshot(
        input string tag
    );
        begin
            $display("[%0t] SNAPSHOT %s done=%0b accel_done=%0b sched_done=%0b hc_state=%0d active_layer=%0d target_store_seen=%0b store_layer=%0d store_valid=%0b pending_load_layer=%0d pending_load_valid=%0b",
                     $realtime,
                     tag,
                     done,
                     dut.vck190_yolov5_top_i.accelerator_done,
                     dut.vck190_yolov5_top_i.scheduler_done,
                     dut.vck190_yolov5_top_i.u_host_control.state,
                     dut.vck190_yolov5_top_i.u_host_control.active_desc.layer_id,
                     target_layer_store_seen,
                     active_store_layer_id,
                     active_store_layer_valid,
                     pending_load_layer_id,
                     pending_load_layer_valid);
            $display("[%0t] SNAPSHOT %s wgt_reads=%0d fmap_reads=%0d fmap_writes=%0d fmap_write_resps=%0d weight_done=%0b fmap_load_done=%0b conv_done=%0b fmap_store_done=%0b",
                     $realtime,
                     tag,
                     wgt_read_cmds,
                     fmap_read_cmds,
                     fmap_write_cmds,
                     fmap_write_resps,
                     dut.vck190_yolov5_top_i.weight_done,
                     dut.vck190_yolov5_top_i.fmap_load_done,
                     dut.vck190_yolov5_top_i.conv_done,
                     dut.vck190_yolov5_top_i.fmap_store_done);
            $display("[%0t] SNAPSHOT %s fmp_store_busy=%0b frame_mode=%0b frame_rd_active=%0b frame_emit_active=%0b frame_store_wait=%0b frame_conv_started=%0b frame_conv_done_q=%0b",
                     $realtime,
                     tag,
                     dut.vck190_yolov5_top_i.u_feature_map_pool.store_busy,
                     dut.vck190_yolov5_top_i.u_feature_map_pool.frame_stream_mode_q,
                     dut.vck190_yolov5_top_i.u_feature_map_pool.frame_rd_active_q,
                     dut.vck190_yolov5_top_i.u_feature_map_pool.frame_emit_active_q,
                     dut.vck190_yolov5_top_i.u_feature_map_pool.frame_store_wait_q,
                     dut.vck190_yolov5_top_i.u_feature_map_pool.frame_conv_started_q,
                     dut.vck190_yolov5_top_i.u_feature_map_pool.frame_conv_done_q);
            $display("[%0t] SNAPSHOT %s frame_px_valid=%0b frame_px_ready=%0b emit_x=%0d rd_row=%0d rd_ch=%0d rd_bytes=%0d rd_data_valid=%0b rd_data_last=%0b",
                     $realtime,
                     tag,
                     dut.vck190_yolov5_top_i.frame_pixel_valid,
                     dut.vck190_yolov5_top_i.frame_pixel_ready,
                     dut.vck190_yolov5_top_i.u_feature_map_pool.frame_emit_x_q,
                     dut.vck190_yolov5_top_i.u_feature_map_pool.frame_rd_row_q,
                     dut.vck190_yolov5_top_i.u_feature_map_pool.frame_rd_ch_q,
                     dut.vck190_yolov5_top_i.u_feature_map_pool.frame_rd_bytes_loaded_q,
                     dut.vck190_yolov5_top_i.fmap_rd_data_valid,
                     dut.vck190_yolov5_top_i.fmap_rd_data_last);
            $display("[%0t] SNAPSHOT %s frame_win_state=%0d load_x=%0d load_y=%0d emit_row=%0d emit_col=%0d flush_row=%0d win_valid=%0b win_done=%0b",
                     $realtime,
                     tag,
                     dut.vck190_yolov5_top_i.u_conv.u_frame_stream6_window_gen.state,
                     dut.vck190_yolov5_top_i.u_conv.u_frame_stream6_window_gen.load_x,
                     dut.vck190_yolov5_top_i.u_conv.u_frame_stream6_window_gen.load_y,
                     dut.vck190_yolov5_top_i.u_conv.u_frame_stream6_window_gen.emit_row_idx,
                     dut.vck190_yolov5_top_i.u_conv.u_frame_stream6_window_gen.emit_col_idx,
                     dut.vck190_yolov5_top_i.u_conv.u_frame_stream6_window_gen.flush_row_idx,
                     dut.vck190_yolov5_top_i.u_conv.frame_valid_window,
                     dut.vck190_yolov5_top_i.u_conv.frame_done_raw);
            $display("[%0t] SNAPSHOT %s wr_cmd_valid=%0b wr_cmd_ready=%0b wr_cmd_open=%0b wr_wait_resp=%0b wr_data_valid=%0b wr_data_ready=%0b fifo_count=%0d half=%0b beats_remaining=%0d burst_sent=%0d burst_size=%0d",
                     $realtime,
                     tag,
                     dut.vck190_yolov5_top_i.u_feature_map_pool.wr_cmd_valid,
                     dut.vck190_yolov5_top_i.u_feature_map_pool.wr_cmd_ready,
                     dut.vck190_yolov5_top_i.u_feature_map_pool.frame_wr_cmd_open_q,
                     dut.vck190_yolov5_top_i.u_feature_map_pool.frame_wr_wait_resp_q,
                     dut.vck190_yolov5_top_i.u_feature_map_pool.wr_data_valid,
                     dut.vck190_yolov5_top_i.u_feature_map_pool.wr_data_ready,
                     dut.vck190_yolov5_top_i.u_feature_map_pool.frame_word_fifo_count_q,
                     dut.vck190_yolov5_top_i.u_feature_map_pool.frame_half_full_q,
                     dut.vck190_yolov5_top_i.u_feature_map_pool.frame_wr_beats_remaining_q,
                     dut.vck190_yolov5_top_i.u_feature_map_pool.frame_wr_burst_beats_sent_q,
                     dut.vck190_yolov5_top_i.u_feature_map_pool.frame_wr_burst_beats_q);
`ifdef USE_MAIN_FULL_FRAME_FIRST_LAYER
            $display("[%0t] SNAPSHOT %s first_layer_bytes=%0d/%0d beats=%0d dump_done=%0b",
                     $realtime,
                     tag,
                     first_layer_stream_bytes_captured,
                     FIRST_LAYER_TOTAL_OUT_BYTES,
                     first_layer_write_beats_seen,
                     first_layer_dump_done);
`endif
        end
    endtask

    assign ddr_obs_act_n   = dut.vck190_yolov5_top_i.u_noc_ddr_bd.vck190_noc_ddr_bd_i.axi_noc_0.inst.MC0_ddrc.inst.noc_ddr4_phy.inst.bm_ddr4_act_n[0];
    assign ddr_obs_adr     = dut.vck190_yolov5_top_i.u_noc_ddr_bd.vck190_noc_ddr_bd_i.axi_noc_0.inst.MC0_ddrc.inst.noc_ddr4_phy.inst.bm_ddr4_adr[0];
    assign ddr_obs_ba      = dut.vck190_yolov5_top_i.u_noc_ddr_bd.vck190_noc_ddr_bd_i.axi_noc_0.inst.MC0_ddrc.inst.noc_ddr4_phy.inst.bm_ddr4_ba[0];
    assign ddr_obs_bg      = dut.vck190_yolov5_top_i.u_noc_ddr_bd.vck190_noc_ddr_bd_i.axi_noc_0.inst.MC0_ddrc.inst.noc_ddr4_phy.inst.bm_ddr4_bg[0];
    assign ddr_obs_cke     = dut.vck190_yolov5_top_i.u_noc_ddr_bd.vck190_noc_ddr_bd_i.axi_noc_0.inst.MC0_ddrc.inst.noc_ddr4_phy.inst.bm_ddr4_cke[0];
    assign ddr_obs_ck_t    = dut.vck190_yolov5_top_i.u_noc_ddr_bd.vck190_noc_ddr_bd_i.axi_noc_0.inst.MC0_ddrc.inst.noc_ddr4_phy.inst.bm_ddr4_ck_t[0];
    assign ddr_obs_ck_c    = dut.vck190_yolov5_top_i.u_noc_ddr_bd.vck190_noc_ddr_bd_i.axi_noc_0.inst.MC0_ddrc.inst.noc_ddr4_phy.inst.bm_ddr4_ck_c[0];
    assign ddr_obs_cs_n    = dut.vck190_yolov5_top_i.u_noc_ddr_bd.vck190_noc_ddr_bd_i.axi_noc_0.inst.MC0_ddrc.inst.noc_ddr4_phy.inst.bm_ddr4_cs_n[0];
    assign ddr_obs_odt     = dut.vck190_yolov5_top_i.u_noc_ddr_bd.vck190_noc_ddr_bd_i.axi_noc_0.inst.MC0_ddrc.inst.noc_ddr4_phy.inst.bm_ddr4_odt[0];
    assign ddr_obs_reset_n = dut.vck190_yolov5_top_i.u_noc_ddr_bd.vck190_noc_ddr_bd_i.axi_noc_0.inst.MC0_ddrc.inst.noc_ddr4_phy.inst.bm_ddr4_reset_n[0];
    assign ddr_obs_dm_n    = dut.vck190_yolov5_top_i.u_noc_ddr_bd.vck190_noc_ddr_bd_i.axi_noc_0.inst.MC0_ddrc.inst.noc_ddr4_phy.inst.bm_ddr4_dm_dbi_n[0];
    assign ddr_obs_dq      = dut.vck190_yolov5_top_i.u_noc_ddr_bd.vck190_noc_ddr_bd_i.axi_noc_0.inst.MC0_ddrc.inst.noc_ddr4_phy.inst.bm_ddr4_dq[0];
    assign ddr_obs_dqs_c   = dut.vck190_yolov5_top_i.u_noc_ddr_bd.vck190_noc_ddr_bd_i.axi_noc_0.inst.MC0_ddrc.inst.noc_ddr4_phy.inst.bm_ddr4_dqs_c[0];
    assign ddr_obs_dqs_t   = dut.vck190_yolov5_top_i.u_noc_ddr_bd.vck190_noc_ddr_bd_i.axi_noc_0.inst.MC0_ddrc.inst.noc_ddr4_phy.inst.bm_ddr4_dqs_t[0];

    vck190_yolov5_top_sim_wrapper dut (
        .start(start),
        .pl_clk0(pl_clk0),
        .pl_resetn0(pl_resetn0),
        .done(done),
        .ddr4_dimm1_act_n(ddr4_dimm1_act_n),
        .ddr4_dimm1_adr(ddr4_dimm1_adr),
        .ddr4_dimm1_ba(ddr4_dimm1_ba),
        .ddr4_dimm1_bg(ddr4_dimm1_bg),
        .ddr4_dimm1_ck_c(ddr4_dimm1_ck_c),
        .ddr4_dimm1_ck_t(ddr4_dimm1_ck_t),
        .ddr4_dimm1_cke(ddr4_dimm1_cke),
        .ddr4_dimm1_cs_n(ddr4_dimm1_cs_n),
        .ddr4_dimm1_dm_n(ddr4_dimm1_dm_n),
        .ddr4_dimm1_dq(ddr4_dimm1_dq),
        .ddr4_dimm1_dqs_c(ddr4_dimm1_dqs_c),
        .ddr4_dimm1_dqs_t(ddr4_dimm1_dqs_t),
        .ddr4_dimm1_odt(ddr4_dimm1_odt),
        .ddr4_dimm1_reset_n(ddr4_dimm1_reset_n)
    );
    
    initial begin
        $timeformat(-9, 2, " ns", 10);
        pl_clk0 = 1'b0;
        forever #(PL_CLK_PERIOD / 2) pl_clk0 = ~pl_clk0;
    end

    initial begin
        pl_resetn0 = 1'b1;
        #(RESET_HOLD_TIME / 2);
        pl_resetn0 = 1'b0;
        $display("[%0t] INFO: testbench asserted reset low.", $realtime);
        #(RESET_HOLD_TIME / 2);
        pl_resetn0 = 1'b1;
        $display("[%0t] INFO: testbench released reset.", $realtime);
    end

    initial begin
        start = 1'b0;
        preload_done      = 1'b0;
        preload_active    = 1'b0;
        wgt_read_cmds     = 0;
        fmap_read_cmds    = 0;
        fmap_write_cmds   = 0;
        fmap_write_resps  = 0;
        ddr_ck_edges      = 0;
        ddr_cmd_events    = 0;
        ddr_data_events   = 0;
        preload_beats_written = 0;
        weight_nonzero_count = 0;
        scheduler_accept_count = 0;
        layer2_conv_valid_count = 0;
        ddr_monitor_enable = 1'b0;
        weight_check_done  = 1'b0;
        target_layer_store_seen = 1'b0;
        active_store_layer_id = '0;
        active_store_layer_valid = 1'b0;
        pending_load_layer_id = '0;
        pending_load_layer_valid = 1'b0;
        pending_load_bank_sel = 1'b0;
        seen_fmap_load_done = 1'b0;
        seen_weight_done = 1'b0;
        seen_conv_done = 1'b0;
        seen_fmap_store_done = 1'b0;
        seen_scheduler_done = 1'b0;
        seen_accelerator_done = 1'b0;
        seen_done = 1'b0;
        seen_layer1_first_conv_valid = 1'b0;
        seen_layer1_first_pixel_handshake = 1'b0;
        seen_layer1_first_window_valid = 1'b0;
        seen_layer1_first_write_beat = 1'b0;
        first_layer_dump_done = 1'b0;
        second_layer_input_dump_done = 1'b0;
        progress_event_count = 0;
        last_progress_time = 0;
`ifdef USE_MAIN_FULL_FRAME_FIRST_LAYER
        first_layer_stream_bytes_captured = 0;
        first_layer_write_beats_seen = 0;
`endif
    end

    initial begin
        wait (pl_resetn0 === 1'b0);
        @(posedge pl_resetn0);
        #(DDR_BOOT_TIME);
        $display("[%0t] INFO: entering DDR preload.", $realtime);
        preload_active = 1'b1;
        ddr_monitor_enable = 1'b1;
        preload_ddr_contents();
        preload_active = 1'b0;
        preload_done = 1'b1;
        $display("[%0t] INFO: DDR responder monitor enabled.", $realtime);
    end

    initial begin
        wait (preload_done === 1'b1);
        @(posedge pl_clk0);
        start = 1'b1;
        @(posedge pl_clk0);
        start = 1'b0;
        $display("[%0t] INFO: start asserted after DDR preload and PHY/Responder boot window.", $realtime);
    end

    always @(ddr_obs_ck_t) begin
        if (ddr_monitor_enable) begin
            ddr_ck_edges = ddr_ck_edges + 1;
            if (ddr_ck_edges <= 6) begin
                $display("[%0t] DDR RESP CLK edge ck_t=%b ck_c=%b", $realtime,
                         ddr_obs_ck_t, ddr_obs_ck_c);
            end
        end
    end

    always @(ddr_obs_act_n or
             ddr_obs_cs_n or
             ddr_obs_adr or
             ddr_obs_ba or
             ddr_obs_bg or
             ddr_obs_cke or
             ddr_obs_odt or
             ddr_obs_reset_n) begin
        if (ddr_monitor_enable) begin
            ddr_cmd_events = ddr_cmd_events + 1;
            if (ddr_cmd_events <= 12) begin
                $display("[%0t] DDR RESP CMD reset_n=%b act_n=%b cs_n=%b cke=%b odt=%b bg=%b ba=%b adr=0x%05h",
                         $realtime,
                         ddr_obs_reset_n,
                         ddr_obs_act_n,
                         ddr_obs_cs_n,
                         ddr_obs_cke,
                         ddr_obs_odt,
                         ddr_obs_bg,
                         ddr_obs_ba,
                         ddr_obs_adr);
            end
        end
    end

    always @(ddr_obs_dm_n or
             ddr_obs_dqs_t or
             ddr_obs_dqs_c or
             ddr_obs_dq) begin
        if (ddr_monitor_enable) begin
            ddr_data_events = ddr_data_events + 1;
            if (ddr_data_events <= 8) begin
                $display("[%0t] DDR RESP DATA dm=%h dqs_t=%h dqs_c=%h dq[15:0]=0x%04h",
                         $realtime,
                         ddr_obs_dm_n,
                         ddr_obs_dqs_t,
                         ddr_obs_dqs_c,
                         ddr_obs_dq[15:0]);
            end
        end
    end

    always @(posedge pl_clk0) begin
        if (dut.vck190_yolov5_top_i.scheduler_valid &&
            dut.vck190_yolov5_top_i.scheduler_accept) begin
            scheduler_accept_count <= scheduler_accept_count + 1;
            if ((scheduler_accept_count < 12) ||
                (dut.vck190_yolov5_top_i.scheduler_desc.layer_id >= (TARGET_LAYER_ID - 1))) begin
                $display("[%0t] SCHED layer=%0d parent=%0d op=%0d inputs=%0d internal=%0b src0=0x%08h src1=0x%08h src2=0x%08h dst=0x%08h wgt=0x%08h",
                         $realtime,
                         dut.vck190_yolov5_top_i.scheduler_desc.layer_id,
                         dut.vck190_yolov5_top_i.scheduler_desc.parent_layer_id,
                         dut.vck190_yolov5_top_i.scheduler_desc.op_type,
                         dut.vck190_yolov5_top_i.scheduler_desc.num_inputs,
                         dut.vck190_yolov5_top_i.scheduler_desc.is_internal,
                         dut.vck190_yolov5_top_i.scheduler_desc.src_addr,
                         dut.vck190_yolov5_top_i.scheduler_desc.src1_addr,
                         dut.vck190_yolov5_top_i.scheduler_desc.src2_addr,
                         dut.vck190_yolov5_top_i.scheduler_desc.dst_addr,
                         dut.vck190_yolov5_top_i.scheduler_desc.weight_addr);
            end
`ifdef USE_EXPANDED_EXPORTED_LAYER_ROM
            if ((dut.vck190_yolov5_top_i.scheduler_desc.num_inputs > 2'd1) ||
                (dut.vck190_yolov5_top_i.scheduler_desc.op_type == OP_ADD) ||
                (dut.vck190_yolov5_top_i.scheduler_desc.op_type == OP_CONCAT)) begin
                $display("[%0t] INFO: expanded ROM reached multi-input layer=%0d op=%0d parent=%0d src0=0x%08h src1=0x%08h src2=0x%08h",
                         $realtime,
                         dut.vck190_yolov5_top_i.scheduler_desc.layer_id,
                         dut.vck190_yolov5_top_i.scheduler_desc.op_type,
                         dut.vck190_yolov5_top_i.scheduler_desc.parent_layer_id,
                         dut.vck190_yolov5_top_i.scheduler_desc.src_addr,
                         dut.vck190_yolov5_top_i.scheduler_desc.src1_addr,
                         dut.vck190_yolov5_top_i.scheduler_desc.src2_addr);
            end
`endif
        end

        if (dut.vck190_yolov5_top_i.fmap_store_start) begin
            progress_event_count <= progress_event_count + 1;
            last_progress_time <= $time;
            active_store_layer_id <= dut.vck190_yolov5_top_i.u_host_control.active_desc.layer_id;
            active_store_layer_valid <= 1'b1;
            $display("[%0t] INFO: fmap store started for layer=%0d dst=0x%08h bypass=%0b",
                     $realtime,
                     dut.vck190_yolov5_top_i.u_host_control.active_desc.layer_id,
                     dut.vck190_yolov5_top_i.fmap_dst_addr,
                     dut.vck190_yolov5_top_i.fmap_bypass_store);
        end

        if (dut.vck190_yolov5_top_i.fmap_store_done && active_store_layer_valid) begin
            if (!seen_fmap_store_done) begin
                seen_fmap_store_done <= 1'b1;
                progress_event_count <= progress_event_count + 1;
                last_progress_time <= $time;
                $display("[%0t] MILESTONE: fmap_store_done layer=%0d",
                         $realtime, active_store_layer_id);
                report_progress_snapshot("fmap_store_done");
            end
`ifdef USE_MAIN_FULL_FRAME_FIRST_LAYER
            if ((active_store_layer_id == 8'd1) && !first_layer_dump_done) begin
                dump_first_layer_output_frame();
                first_layer_dump_done <= 1'b1;
            end
`else
            if ((active_store_layer_id == 8'd1) && !first_layer_dump_done) begin
                dump_first_layer_output_tile();
                first_layer_dump_done <= 1'b1;
            end
`endif
            if (active_store_layer_id == TARGET_LAYER_ID[7:0]) begin
                target_layer_store_seen <= 1'b1;
            end
            active_store_layer_valid <= 1'b0;
        end

        if (dut.vck190_yolov5_top_i.conv_start &&
            (dut.vck190_yolov5_top_i.u_host_control.active_desc.layer_id == 8'd1)) begin
`ifdef USE_MAIN_FULL_FRAME_FIRST_LAYER
            first_layer_stream_bytes_captured <= 0;
            first_layer_write_beats_seen <= 0;
            first_layer_dump_done <= 1'b0;
`endif
        end

        if (dut.vck190_yolov5_top_i.conv_start &&
            (dut.vck190_yolov5_top_i.u_host_control.active_desc.layer_id == 8'd2)) begin
            $display("[%0t] INFO: layer2 conv_start weights={%0d,%0d,%0d,%0d,%0d,%0d,%0d,%0d,%0d} bias0=%0d m0=%0d n0=%0d stride=%0d",
                     $realtime,
                     $signed(dut.vck190_yolov5_top_i.weight_tile[0][0][0]),
                     $signed(dut.vck190_yolov5_top_i.weight_tile[0][0][1]),
                     $signed(dut.vck190_yolov5_top_i.weight_tile[0][0][2]),
                     $signed(dut.vck190_yolov5_top_i.weight_tile[0][0][3]),
                     $signed(dut.vck190_yolov5_top_i.weight_tile[0][0][4]),
                     $signed(dut.vck190_yolov5_top_i.weight_tile[0][0][5]),
                     $signed(dut.vck190_yolov5_top_i.weight_tile[0][0][6]),
                     $signed(dut.vck190_yolov5_top_i.weight_tile[0][0][7]),
                     $signed(dut.vck190_yolov5_top_i.weight_tile[0][0][8]),
                     $signed(dut.vck190_yolov5_top_i.bias_tile[0]),
                     $signed(dut.vck190_yolov5_top_i.requant_m_tile[0]),
                     $signed(dut.vck190_yolov5_top_i.requant_n_tile[0]),
                     dut.vck190_yolov5_top_i.conv_stride_cfg);
        end

        if (dut.vck190_yolov5_top_i.conv_valid &&
            (dut.vck190_yolov5_top_i.u_host_control.active_desc.layer_id == 8'd2)) begin
            layer2_conv_valid_count <= layer2_conv_valid_count + 1;
            if (layer2_conv_valid_count < 8) begin
                $display("[%0t] INFO: layer2 conv_valid x=%0d y=%0d out0=%0d",
                         $realtime,
                         dut.vck190_yolov5_top_i.conv_x,
                         dut.vck190_yolov5_top_i.conv_y,
                         $signed(dut.vck190_yolov5_top_i.conv_out[0]));
            end
        end

        if (dut.vck190_yolov5_top_i.fmap_load_start && !preload_active) begin
            pending_load_layer_id <= dut.vck190_yolov5_top_i.fmap_layer_id;
            pending_load_layer_valid <= 1'b1;
            pending_load_bank_sel <= dut.vck190_yolov5_top_i.fmap_load_bank_sel;
            $display("[%0t] INFO: fmap load started for layer=%0d src=0x%08h bank=%0d inputs=%0d",
                     $realtime,
                     dut.vck190_yolov5_top_i.fmap_layer_id,
                     dut.vck190_yolov5_top_i.fmap_src_addr,
                     dut.vck190_yolov5_top_i.fmap_load_bank_sel,
                     dut.vck190_yolov5_top_i.fmap_num_inputs);
        end

        if (dut.vck190_yolov5_top_i.fmap_load_done && pending_load_layer_valid && !preload_active) begin
            if (!seen_fmap_load_done) begin
                seen_fmap_load_done <= 1'b1;
                progress_event_count <= progress_event_count + 1;
                last_progress_time <= $time;
                $display("[%0t] MILESTONE: fmap_load_done layer=%0d bank=%0d",
                         $realtime, pending_load_layer_id, pending_load_bank_sel);
                report_progress_snapshot("fmap_load_done");
            end
            if ((pending_load_layer_id == 8'd2) && !second_layer_input_dump_done) begin
                dump_loaded_input_tile(SECOND_LAYER_INPUT_DUMP_PATH, pending_load_bank_sel, 32);
                second_layer_input_dump_done <= 1'b1;
            end
            pending_load_layer_valid <= 1'b0;
        end

        if (dut.vck190_yolov5_top_i.wgt_axi_arvalid && dut.vck190_yolov5_top_i.wgt_axi_arready) begin
            wgt_read_cmds <= wgt_read_cmds + 1;
            if ((wgt_read_cmds < 8) ||
                (dut.vck190_yolov5_top_i.u_host_control.active_desc.layer_id >= TARGET_VERBOSE_FLOOR[7:0])) begin
                $display("[%0t] AXI WGT  AR addr=0x%016h len=%0d",
                         $realtime,
                         dut.vck190_yolov5_top_i.wgt_axi_araddr,
                         dut.vck190_yolov5_top_i.wgt_axi_arlen + 1);
            end
        end

        if (dut.vck190_yolov5_top_i.weight_done && !weight_check_done) begin
            if (!seen_weight_done) begin
                seen_weight_done <= 1'b1;
                progress_event_count <= progress_event_count + 1;
                last_progress_time <= $time;
                $display("[%0t] MILESTONE: weight_done layer=%0d",
                         $realtime,
                         dut.vck190_yolov5_top_i.u_host_control.active_desc.layer_id);
                report_progress_snapshot("weight_done");
            end
            weight_check_done <= 1'b1;
            report_weight_tile_snapshot();
        end

        if (dut.vck190_yolov5_top_i.conv_done && !seen_conv_done) begin
            seen_conv_done <= 1'b1;
            progress_event_count <= progress_event_count + 1;
            last_progress_time <= $time;
            $display("[%0t] MILESTONE: conv_done layer=%0d conv_x=%0d conv_y=%0d",
                     $realtime,
                     dut.vck190_yolov5_top_i.u_host_control.active_desc.layer_id,
                     dut.vck190_yolov5_top_i.conv_x,
                     dut.vck190_yolov5_top_i.conv_y);
            report_progress_snapshot("conv_done");
        end

        if (!seen_layer1_first_conv_valid &&
            dut.vck190_yolov5_top_i.conv_valid &&
            (dut.vck190_yolov5_top_i.u_host_control.active_desc.layer_id == 8'd1)) begin
            seen_layer1_first_conv_valid <= 1'b1;
            progress_event_count <= progress_event_count + 1;
            last_progress_time <= $time;
            $display("[%0t] MILESTONE: layer1 first conv_valid x=%0d y=%0d out0=%0d out1=%0d",
                     $realtime,
                     dut.vck190_yolov5_top_i.conv_x,
                     dut.vck190_yolov5_top_i.conv_y,
                     $signed(dut.vck190_yolov5_top_i.conv_out[0]),
                     $signed(dut.vck190_yolov5_top_i.conv_out[1]));
            report_progress_snapshot("layer1_first_conv_valid");
        end

        if (!seen_layer1_first_pixel_handshake &&
            dut.vck190_yolov5_top_i.frame_pixel_valid &&
            dut.vck190_yolov5_top_i.frame_pixel_ready &&
            (dut.vck190_yolov5_top_i.u_host_control.active_desc.layer_id == 8'd1)) begin
            seen_layer1_first_pixel_handshake <= 1'b1;
            progress_event_count <= progress_event_count + 1;
            last_progress_time <= $time;
            $display("[%0t] MILESTONE: layer1 first frame pixel handshake px={%0d,%0d,%0d}",
                     $realtime,
                     dut.vck190_yolov5_top_i.frame_pixel_in[0],
                     dut.vck190_yolov5_top_i.frame_pixel_in[1],
                     dut.vck190_yolov5_top_i.frame_pixel_in[2]);
            report_progress_snapshot("layer1_first_frame_pixel");
        end

        if (!seen_layer1_first_window_valid &&
            dut.vck190_yolov5_top_i.u_conv.frame_valid_window &&
            (dut.vck190_yolov5_top_i.u_host_control.active_desc.layer_id == 8'd1)) begin
            seen_layer1_first_window_valid <= 1'b1;
            progress_event_count <= progress_event_count + 1;
            last_progress_time <= $time;
            $display("[%0t] MILESTONE: layer1 first window valid x=%0d y=%0d w00={%0d,%0d,%0d}",
                     $realtime,
                     dut.vck190_yolov5_top_i.u_conv.frame_window_x,
                     dut.vck190_yolov5_top_i.u_conv.frame_window_y,
                     $signed(dut.vck190_yolov5_top_i.u_conv.frame_window_data[0][0]),
                     $signed(dut.vck190_yolov5_top_i.u_conv.frame_window_data[1][0]),
                     $signed(dut.vck190_yolov5_top_i.u_conv.frame_window_data[2][0]));
            report_progress_snapshot("layer1_first_window_valid");
        end

        if (dut.vck190_yolov5_top_i.fmap_rd_axi_arvalid && dut.vck190_yolov5_top_i.fmap_rd_axi_arready) begin
            fmap_read_cmds <= fmap_read_cmds + 1;
`ifdef USE_MAIN_FULL_FRAME_FIRST_LAYER
            if (fmap_read_cmds < 8) begin
`else
            if ((fmap_read_cmds < 8) ||
                (dut.vck190_yolov5_top_i.u_host_control.active_desc.layer_id >= TARGET_VERBOSE_FLOOR[7:0])) begin
`endif
                $display("[%0t] AXI FMAP RD AR addr=0x%016h len=%0d",
                         $realtime,
                         dut.vck190_yolov5_top_i.fmap_rd_axi_araddr,
                         dut.vck190_yolov5_top_i.fmap_rd_axi_arlen + 1);
            end
        end

        if (dut.vck190_yolov5_top_i.fmap_wr_axi_awvalid && dut.vck190_yolov5_top_i.fmap_wr_axi_awready) begin
            if (!preload_active) begin
                fmap_write_cmds <= fmap_write_cmds + 1;
            end
`ifdef USE_MAIN_FULL_FRAME_FIRST_LAYER
            if ((preload_active && (preload_beats_written < 4)) ||
                (!preload_active && (fmap_write_cmds < 8))) begin
`else
            if ((preload_active && (preload_beats_written < 4)) ||
                (!preload_active &&
                 ((fmap_write_cmds < 8) ||
                  (active_store_layer_valid &&
                   (active_store_layer_id >= TARGET_VERBOSE_FLOOR[7:0]))))) begin
`endif
                $display("[%0t] AXI FMAP WR AW addr=0x%016h len=%0d%s",
                         $realtime,
                         dut.vck190_yolov5_top_i.fmap_wr_axi_awaddr,
                         dut.vck190_yolov5_top_i.fmap_wr_axi_awlen + 1,
                         preload_active ? " [preload]" : "");
            end
        end

`ifdef USE_MAIN_FULL_FRAME_FIRST_LAYER
        if (!preload_active &&
            (dut.vck190_yolov5_top_i.u_host_control.active_desc.layer_id == 8'd1) &&
            dut.vck190_yolov5_top_i.u_feature_map_pool.frame_stream_mode_q &&
            dut.vck190_yolov5_top_i.fmap_wr_data_valid &&
            dut.vck190_yolov5_top_i.fmap_wr_data_ready) begin
            if (!seen_layer1_first_write_beat) begin
                seen_layer1_first_write_beat <= 1'b1;
                progress_event_count <= progress_event_count + 1;
                last_progress_time <= $time;
                $display("[%0t] MILESTONE: layer1 first write beat data[31:0]=0x%08h last=%0b",
                         $realtime,
                         dut.vck190_yolov5_top_i.fmap_wr_data[31:0],
                         dut.vck190_yolov5_top_i.fmap_wr_data_last);
                report_progress_snapshot("layer1_first_write_beat");
            end
            first_layer_write_beats_seen <= first_layer_write_beats_seen + 1;
            for (x = 0; x < AXI_BEAT_BYTES; x = x + 1) begin
                if (first_layer_stream_bytes_captured + x < FIRST_LAYER_TOTAL_OUT_BYTES) begin
                    first_layer_stream_bytes[first_layer_stream_bytes_captured + x] <=
                        dut.vck190_yolov5_top_i.fmap_wr_data[x*8 +: 8];
                end
            end
            if (first_layer_stream_bytes_captured + AXI_BEAT_BYTES > FIRST_LAYER_TOTAL_OUT_BYTES) begin
                first_layer_stream_bytes_captured <= FIRST_LAYER_TOTAL_OUT_BYTES;
            end else begin
                first_layer_stream_bytes_captured <= first_layer_stream_bytes_captured + AXI_BEAT_BYTES;
            end
            if (((first_layer_write_beats_seen + 1) % 1024) == 0) begin
                progress_event_count <= progress_event_count + 1;
                last_progress_time <= $time;
                $display("[%0t] INFO: first-layer stream progress beats=%0d bytes=%0d/%0d",
                         $realtime,
                         first_layer_write_beats_seen + 1,
                         ((first_layer_write_beats_seen + 1) * AXI_BEAT_BYTES > FIRST_LAYER_TOTAL_OUT_BYTES) ?
                             FIRST_LAYER_TOTAL_OUT_BYTES : ((first_layer_write_beats_seen + 1) * AXI_BEAT_BYTES),
                         FIRST_LAYER_TOTAL_OUT_BYTES);
            end
        end
`endif

        if (dut.vck190_yolov5_top_i.fmap_wr_axi_bvalid && dut.vck190_yolov5_top_i.fmap_wr_axi_bready) begin
            if (!preload_active) begin
                fmap_write_resps <= fmap_write_resps + 1;
            end
`ifdef USE_MAIN_FULL_FRAME_FIRST_LAYER
            if ((preload_active && (preload_beats_written < 4)) ||
                (!preload_active && (fmap_write_resps < 8))) begin
`else
            if ((preload_active && (preload_beats_written < 4)) ||
                (!preload_active &&
                 ((fmap_write_resps < 8) ||
                  (active_store_layer_valid &&
                   (active_store_layer_id >= TARGET_VERBOSE_FLOOR[7:0]))))) begin
`endif
                $display("[%0t] AXI FMAP WR B resp=%0h%s layer=%0d",
                         $realtime,
                         dut.vck190_yolov5_top_i.fmap_wr_axi_bresp,
                         preload_active ? " [preload]" : "",
                         active_store_layer_valid ? active_store_layer_id : 8'hff);
            end
        end

        if (dut.vck190_yolov5_top_i.scheduler_done && !seen_scheduler_done) begin
            seen_scheduler_done <= 1'b1;
            progress_event_count <= progress_event_count + 1;
            last_progress_time <= $time;
            $display("[%0t] MILESTONE: scheduler_done", $realtime);
            report_progress_snapshot("scheduler_done");
        end

        if (dut.vck190_yolov5_top_i.accelerator_done && !seen_accelerator_done) begin
            seen_accelerator_done <= 1'b1;
            progress_event_count <= progress_event_count + 1;
            last_progress_time <= $time;
            $display("[%0t] MILESTONE: accelerator_done", $realtime);
            report_progress_snapshot("accelerator_done");
        end

        if (done && !seen_done) begin
            seen_done <= 1'b1;
            progress_event_count <= progress_event_count + 1;
            last_progress_time <= $time;
            $display("[%0t] MILESTONE: top-level done asserted", $realtime);
            report_progress_snapshot("done");
        end
    end

    initial begin
`ifdef USE_MAIN_FULL_FRAME_FIRST_LAYER
        wait (done === 1'b1);
        repeat (POST_DONE_DRAIN_CYCLES) @(posedge pl_clk0);
`else
        wait (target_layer_store_seen === 1'b1);
        repeat (10) @(posedge pl_clk0);
`endif
`ifndef USE_EXPANDED_EXPORTED_LAYER_ROM
        if (!first_layer_dump_done) begin
            dump_first_layer_output_tile();
            first_layer_dump_done = 1'b1;
        end
        dump_second_layer_output_tile();
`endif
        if ((ddr_cmd_events == 0) && (ddr_ck_edges == 0)) begin
            $fatal(1, "[%0t] ERROR: internal DDR PHY/responder observed no command/clock activity. ddr_data_events=%0d",
                   $realtime, ddr_data_events);
        end
        if (!weight_check_done) begin
            $fatal(1, "[%0t] ERROR: target layer store completed before weight snapshot check ran.",
                   $realtime);
        end
`ifndef USE_EXPANDED_EXPORTED_LAYER_ROM
        if (!second_layer_input_dump_done) begin
            $fatal(1, "[%0t] ERROR: second-layer input dump was never captured.", $realtime);
        end
`endif
        $display("[%0t] INFO: simulation completed. target_layer=%0d done=%0b, wgt_reads=%0d, fmap_reads=%0d, fmap_writes=%0d, fmap_write_resps=%0d, ddr_ck_edges=%0d, ddr_cmd_events=%0d, ddr_data_events=%0d",
                 $realtime, TARGET_LAYER_ID, done, wgt_read_cmds, fmap_read_cmds, fmap_write_cmds, fmap_write_resps,
                 ddr_ck_edges, ddr_cmd_events, ddr_data_events);
        $display("[%0t] INFO: layer2 conv_valid_count=%0d", $realtime, layer2_conv_valid_count);
        $finish;
    end

    initial begin
        wait (preload_done === 1'b1);
        while (done !== 1'b1) begin
            #(WATCHDOG_INTERVAL);
            if (done !== 1'b1) begin
                $display("[%0t] WATCHDOG: no completion yet, idle_for=%0t progress_events=%0d",
                         $realtime, ($time - last_progress_time), progress_event_count);
                report_progress_snapshot("watchdog");
            end
        end
    end

    initial begin
        #(RESET_HOLD_TIME + DDR_BOOT_TIME + SIM_TIMEOUT_TIME);
        report_progress_snapshot("timeout");
        $fatal(1, "[%0t] ERROR: timeout waiting for done. done=%0b, wgt_reads=%0d, fmap_reads=%0d, fmap_writes=%0d, fmap_write_resps=%0d, ddr_ck_edges=%0d, ddr_cmd_events=%0d, ddr_data_events=%0d progress_events=%0d last_progress=%0t",
               $realtime, done, wgt_read_cmds, fmap_read_cmds, fmap_write_cmds, fmap_write_resps,
               ddr_ck_edges, ddr_cmd_events, ddr_data_events, progress_event_count, last_progress_time);
    end
endmodule
