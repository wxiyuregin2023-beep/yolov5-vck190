open_project project.xpr
set bd [lindex [get_files -quiet */vck190_noc_ddr_bd.bd] 0]
set xci [lindex [get_files -quiet *vck190_noc_ddr_bd_axi_noc_0_1.xci] 0]
if {$bd ne ""} {
  catch {set_property GENERATE_SYNTH_CHECKPOINT 0 $bd}
  catch {set_property SYNTH_CHECKPOINT_MODE None $bd}
}
if {$xci ne ""} {
  catch {set_property GENERATE_SYNTH_CHECKPOINT 0 $xci}
  catch {set_property SYNTH_CHECKPOINT_MODE None $xci}
}
update_compile_order -fileset sources_1
report_compile_order -fileset sources_1 -used_in synthesis
close_project
