onbreak {quit -force}
onerror {quit -force}

asim +access +r +m+xlnoc  -L xilinx_vip -L xil_defaultlib -L noc_nps_v1_0_0 -L unisims_ver -L unimacro_ver -L secureip -O5 xil_defaultlib.xlnoc xil_defaultlib.glbl

set NumericStdNoWarnings 1
set StdArithNoWarnings 1

do {wave.do}

view wave
view structure

do {xlnoc.udo}

run 1000ns

endsim

quit -force
