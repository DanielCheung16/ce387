
setenv LMC_TIMEUNIT -9
vlib work
vmap work work

vlog -work work "../sv/bram.sv"
vlog -work work "../sv/bram_dual_port.sv"
vlog -work work "../sv/matmul.sv"
vlog -work work "../sv/matmul_top.sv"
vlog -work work "../sv/matmul_tb.sv"

#-voptargs=+acc:Enable signal visibility,-c:no GUI, -wlf: way to save waveform
# -noupdate: donot switch the wave window; -L work: for link the library; -wlf:the path to save waveform
vsim -classdebug -voptargs=+acc +notimingchecks -L work work.matmul_tb -wlf matmul.wlf

do wave.do

run -all
