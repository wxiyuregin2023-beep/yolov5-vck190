open_project "c:/Users/LOCC/Desktop/yolov5/fpga/project/project.xpr"

set_property top tb_vck190_yolov5 [get_filesets sim_1]

set out_fp [open "c:/Users/LOCC/Desktop/yolov5/fpga/project/cmdline_sim_files.txt" "w"]
foreach f [get_files -compile_order sources -used_in simulation -of_objects [get_filesets sim_1]] {
    set file_type [get_property FILE_TYPE $f]
    set lib [get_property LIBRARY $f]
    puts $out_fp "$f|$file_type|$lib"
}
close $out_fp

close_project
exit
