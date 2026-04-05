open_project project.xpr
set fs [get_filesets sources_1]
foreach f [get_files -of_objects $fs] {
  if {[string match *vck190_noc_ddr_bd_axi_noc_0_1* $f]} {puts $f}
}
close_project
