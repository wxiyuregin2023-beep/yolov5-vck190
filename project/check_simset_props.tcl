open_project project.xpr
set simset [get_filesets sim_1]
puts "TOP=[get_property top $simset]"
catch {puts "DEFINES=[get_property verilog_define $simset]"}
catch {puts "XVLOG_OPTS=[get_property xsim.compile.xvlog.more_options $simset]"}
catch {puts "INC_DIRS=[get_property include_dirs $simset]"}
close_project
