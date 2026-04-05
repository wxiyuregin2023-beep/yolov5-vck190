open_project project.xpr
set_param project.enableCentralSimRepo 0
set_property top vck190_yolov5_top [get_filesets sources_1]
set_property top tb_vck190_yolov5 [get_filesets sim_1]
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1
launch_simulation -scripts_only -run_dir {C:/Users/LOCC/Desktop/yolov5/fpga/project/.simcheck/xsim}
close_project
puts "simulation script generation completed"
