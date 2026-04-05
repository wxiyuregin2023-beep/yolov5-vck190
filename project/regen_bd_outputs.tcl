open_project project.xpr
set bd_file [lindex [get_files -quiet */vck190_noc_ddr_bd.bd] 0]
if {$bd_file eq ""} { error "BD file not found" }
generate_target all $bd_file
update_compile_order -fileset sources_1
close_project
puts "bd output products regenerated"
