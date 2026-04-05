open_project project.xpr
set bd [lindex [get_files -quiet */vck190_noc_ddr_bd.bd] 0]
set_property GENERATE_SYNTH_CHECKPOINT 0 $bd
set_property SYNTH_CHECKPOINT_MODE None $bd
puts "GEN=[get_property GENERATE_SYNTH_CHECKPOINT $bd]"
puts "MODE=[get_property SYNTH_CHECKPOINT_MODE $bd]"
close_project
