set repo_root {C:/Users/LOCC/Desktop/yolov5}
set script_dir {C:/Users/LOCC/Desktop/yolov5/fpga/project}
set proj {C:/Users/LOCC/Desktop/yolov5/fpga/project/project.xpr}

if {![file exists $proj]} {
    error "Project file not found: $proj"
}

open_project $proj
set src_files [list \
    {C:/Users/LOCC/Desktop/yolov5/fpga/frame_stream6_window_gen.sv} \
    {C:/Users/LOCC/Desktop/yolov5/fpga/frame_conv6_first_layer.sv}]
foreach f $src_files {
    if {[llength [get_files -quiet $f]] == 0} {
        add_files -fileset sources_1 $f
    }
}
set sim_file {C:/Users/LOCC/Desktop/yolov5/fpga/tb_frame_conv6_first_layer.sv}
if {[llength [get_files -quiet $sim_file]] == 0} {
    add_files -fileset sim_1 $sim_file
}
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1
close_project
