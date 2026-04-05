open_project "c:/Users/LOCC/Desktop/yolov5/fpga/project/project.xpr"

set_property top tb_vck190_yolov5 [get_filesets sim_1]

file mkdir "c:/Users/LOCC/Desktop/yolov5/fpga/project/cmdline_sim"
export_simulation -of_objects [get_filesets sim_1] \
  -simulator xsim \
  -directory "c:/Users/LOCC/Desktop/yolov5/fpga/project/cmdline_sim" \
  -force

close_project
exit
