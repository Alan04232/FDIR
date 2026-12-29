vlib questa_lib/work
vlib questa_lib/msim

vlib questa_lib/msim/xpm
vlib questa_lib/msim/xil_defaultlib

vmap xpm questa_lib/msim/xpm
vmap xil_defaultlib questa_lib/msim/xil_defaultlib

vlog -work xpm  -incr -mfcu  -sv "+incdir+../../../../../../2026.1/Vivado/data/rsb/busdef" "+incdir+../../../../mainproject.gen/sources_1/ip/ila_0/hdl/verilog" \
"D:/2026.1/Vivado/data/ip/xpm/xpm_cdc/hdl/xpm_cdc.sv" \
"D:/2026.1/Vivado/data/ip/xpm/xpm_memory/hdl/xpm_memory.sv" \

vlog -work xil_defaultlib  -incr -mfcu  "+incdir+../../../../../../2026.1/Vivado/data/rsb/busdef" "+incdir+../../../../mainproject.gen/sources_1/ip/ila_0/hdl/verilog" \
"../../../../mainproject.gen/sources_1/ip/ila_0/sim/ila_0.v" \

vlog -work xil_defaultlib \
"glbl.v"

