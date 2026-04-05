open_project project.xpr
set bd [lindex [get_files -quiet */vck190_noc_ddr_bd.bd] 0]
if {$bd eq ""} { error "BD file not found" }
set_property GENERATE_SYNTH_CHECKPOINT 0 $bd
set_property SYNTH_CHECKPOINT_MODE None $bd
update_compile_order -fileset sources_1
save_project
close_project
puts "bd checkpoint mode updated"
