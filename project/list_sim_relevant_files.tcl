open_project project.xpr
set simset [get_filesets sim_1]
puts "TOP=[get_property top $simset]"
foreach f [get_files -compile_order sources -used_in simulation -of_objects $simset] {
  if {[string match *ddr_responder* $f] || [string match *ddr_model_wrapper* $f] || [string match *MC0_ddrc_0_phy* $f] || [string match *vck190_noc_ddr_bd* $f]} {puts $f}
}
close_project
