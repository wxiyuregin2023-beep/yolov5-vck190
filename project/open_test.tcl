puts [pwd]
set proj {C:/Users/LOCC/Desktop/yolov5/fpga/project/project.xpr}
puts "proj=$proj exists=[file exists $proj]"
open_project $proj
puts "opened"
close_project
