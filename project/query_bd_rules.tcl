create_project -in_memory -part xcvc1902-vsva2197-2MP-e-S
set_property board_part xilinx.com:vck190:part0:3.1 [current_project]
create_bd_design test_bd
set cips [create_bd_cell -type ip -vlnv xilinx.com:ip:versal_cips:* versal_cips_0]
puts "CIPS=$cips"
puts "rules=[get_bd_automation_rules]"
exit
