open_project project.xpr
set_property top vck190_yolov5_top [get_filesets sources_1]
update_compile_order -fileset sources_1
synth_design -rtl -name rtl_check
close_project
puts "rtl elaboration completed"
