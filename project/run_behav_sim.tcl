open_project "c:/Users/LOCC/Desktop/yolov5/fpga/project/project.xpr"

set_property top tb_vck190_yolov5 [get_filesets sim_1]

reset_simulation [get_filesets sim_1]
launch_simulation -simset sim_1 -mode behavioral
run all
close_sim
close_project
exit
