open_project project.xpr
set f [lindex [get_files -quiet *project.gen/sources_1/bd/vck190_noc_ddr_bd/ip/vck190_noc_ddr_bd_axi_noc_0_1/synth/vck190_noc_ddr_bd_axi_noc_0_1.v] 0]
puts "FILE=$f"
if {$f ne ""} {
  puts "TYPE=[get_property FILE_TYPE $f]"
  puts "USED_IN_SYNTHESIS=[get_property USED_IN_SYNTHESIS $f]"
  puts "IS_GLOBAL_INCLUDE=[get_property IS_GLOBAL_INCLUDE $f]"
  puts "LIBRARY=[get_property LIBRARY $f]"
}
close_project
