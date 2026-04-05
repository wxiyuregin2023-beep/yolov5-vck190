onbreak {quit -force}
onerror {quit -force}

asim +access +r +m+ddr_responder_0  -L xilinx_vip -L xil_defaultlib -L unisims_ver -L unimacro_ver -L secureip -O5 xil_defaultlib.ddr_responder_0 xil_defaultlib.glbl

set NumericStdNoWarnings 1
set StdArithNoWarnings 1

do {wave.do}

view wave
view structure

do {ddr_responder_0.udo}

run 1000ns

endsim

quit -force
