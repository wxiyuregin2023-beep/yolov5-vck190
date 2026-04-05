open_project project.xpr
puts "FILES_START"
foreach f [get_files -quiet *vck190_noc_ddr_bd_axi_noc_0_1*] {puts $f}
puts "FILES_END"
close_project
