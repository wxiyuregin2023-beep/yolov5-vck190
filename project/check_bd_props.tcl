open_project project.xpr
set bd [lindex [get_files -quiet */vck190_noc_ddr_bd.bd] 0]
puts "BD=$bd"
if {$bd ne ""} {
  foreach p {FILE_TYPE GENERATE_SYNTH_CHECKPOINT SYNTH_CHECKPOINT_MODE USED_IN_SYNTHESIS IS_ENABLED} {
    catch {puts "$p=[get_property $p $bd]"}
  }
}
set xci [lindex [get_files -quiet *vck190_noc_ddr_bd_axi_noc_0_1.xci] 0]
puts "XCI=$xci"
if {$xci ne ""} {
  foreach p {FILE_TYPE USED_IN_SYNTHESIS IS_ENABLED GENERATE_SYNTH_CHECKPOINT SYNTH_CHECKPOINT_MODE} {
    catch {puts "XCI_$p=[get_property $p $xci]"}
  }
}
close_project
