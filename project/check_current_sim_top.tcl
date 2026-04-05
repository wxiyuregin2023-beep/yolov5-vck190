open_project project.xpr
set simset [get_filesets sim_1]
puts "SIM_TOP=[get_property top $simset]"
puts "SIM_MODE=[get_property simulator_language $simset]"
foreach f [get_files -of_objects $simset] { if {[string match *tb_vck190_yolov5.sv $f] || [string match *vck190_yolov5_top_sim_wrapper.v $f]} { puts $f } }
close_project
