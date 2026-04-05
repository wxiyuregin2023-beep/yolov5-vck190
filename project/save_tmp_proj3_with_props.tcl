open_project project.xpr
set bd [lindex [get_files -quiet */vck190_noc_ddr_bd.bd] 0]
set_property GENERATE_SYNTH_CHECKPOINT 0 $bd
set_property SYNTH_CHECKPOINT_MODE None $bd
save_project_as tmp_proj3 C:/Users/LOCC/Desktop/yolov5/fpga/project -force
close_project
