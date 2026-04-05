set tb_path /tb_frame_conv6_first_layer
set dut_path ${tb_path}/dut
set win_path ${dut_path}/u_frame_stream6_window_gen
set mac_path ${dut_path}/u_conv6_mac_core

if {[llength [current_wave_config]] == 0} {
    create_wave_config
}

proc try_add_wave {group signal_path} {
    if {[llength [get_objects -quiet $signal_path]] > 0} {
        add_wave -into $group $signal_path
    }
}

proc try_log_wave {signal_path} {
    if {[llength [get_objects -quiet $signal_path]] > 0} {
        log_wave $signal_path
    }
}

set grp_ctrl [add_wave_group "Control"]
foreach sig [list \
    ${tb_path}/clk \
    ${tb_path}/rst_n \
    ${tb_path}/start \
    ${tb_path}/pixel_valid \
    ${tb_path}/pixel_ready \
    ${tb_path}/out_valid \
    ${tb_path}/out_x \
    ${tb_path}/out_y \
    ${tb_path}/done \
    ${tb_path}/pixel_count \
    ${tb_path}/output_count \
    ${win_path}/state \
    ${win_path}/load_x \
    ${win_path}/load_y \
    ${win_path}/emit_row_idx \
    ${win_path}/emit_col_idx \
    ${win_path}/flush_row_idx] {
    try_add_wave $grp_ctrl $sig
    try_log_wave $sig
}

set grp_input [add_wave_group "Input Stream"]
foreach sig [list \
    ${tb_path}/pixel_in \
    ${tb_path}/input_frame \
    ${tb_path}/INPUT_MEM] {
    try_add_wave $grp_input $sig
}
foreach sig [list \
    ${tb_path}/pixel_in \
    ${tb_path}/input_frame] {
    try_log_wave $sig
}

set grp_work [add_wave_group "Working Set"]
foreach sig [list \
    ${win_path}/line_buf \
    ${dut_path}/window_data \
    ${win_path}/window_data \
    ${win_path}/window_x \
    ${win_path}/window_y \
    ${win_path}/valid_window] {
    try_add_wave $grp_work $sig
    try_log_wave $sig
}

set grp_weight [add_wave_group "Weights And Quant"]
foreach sig [list \
    ${tb_path}/weight_in \
    ${tb_path}/bias_in \
    ${tb_path}/requant_m_in \
    ${tb_path}/requant_n_in] {
    try_add_wave $grp_weight $sig
    try_log_wave $sig
}

set grp_mac [add_wave_group "MAC"]
foreach sig [list \
    ${mac_path}/window_data \
    ${mac_path}/weight_in \
    ${mac_path}/conv_out \
    ${mac_path}/valid_out \
    ${mac_path}/x_out \
    ${mac_path}/y_out] {
    try_add_wave $grp_mac $sig
    try_log_wave $sig
}

set grp_out [add_wave_group "Outputs"]
foreach sig [list \
    ${dut_path}/out_data \
    ${tb_path}/out_data \
    ${tb_path}/output_frame \
    ${tb_path}/RTL_DUMP_PATH] {
    try_add_wave $grp_out $sig
}
foreach sig [list \
    ${tb_path}/out_data \
    ${tb_path}/output_frame] {
    try_log_wave $sig
}

set_property needs_save false [current_wave_config]
puts "Loaded frame_conv6_first_layer waveform groups."
