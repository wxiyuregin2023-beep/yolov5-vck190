set repo_root {C:/Users/LOCC/Desktop/yolov5}
set script_dir {C:/Users/LOCC/Desktop/yolov5/fpga/project}
set proj {C:/Users/LOCC/Desktop/yolov5/fpga/project/project.xpr}

open_project $proj

set simset [get_filesets sim_1]
set_property top tb_vck190_yolov5 $simset
set_property top_lib xil_defaultlib $simset
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1

launch_simulation -simset sim_1 -mode behavioral

puts ""
puts "Behavioral simulation for model.1.conv is ready in the GUI under tb_vck190_yolov5."
puts "Wave groups are loaded from tb_vck190_yolov5_behav.wcfg."
puts "RTL dump target:"
puts "  C:/Users/LOCC/Desktop/yolov5/fpga/project/project.sim/sim_1/behav/xsim/conv_00_q_nchw_int8.txt"
puts ""
puts "After simulation finishes, run this in a terminal for point-by-point compare:"
puts "  python fpga/compare_rtl_conv_outputs.py --rtl-dir fpga/project/project.sim/sim_1/behav/xsim --layers 0"
