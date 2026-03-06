
setenv LMC_TIMEUNIT -9
vlib work
vmap work work

# RTL - Compile in order of dependency
vlog -work work +cover "../sv/butterfly.sv"
vlog -work work +cover "../sv/bit_reversal.sv"
vlog -work work +cover "../sv/fft_stage.sv"
vlog -work work +cover "../sv/s2p_buffer.sv"
vlog -work work +cover "../sv/p2s_buffer.sv"
vlog -work work +cover "../sv/fft_top.sv"

# UVM library
vlog -work work +incdir+$env(UVM_HOME)/src $env(UVM_HOME)/src/uvm.sv
vlog -work work +incdir+$env(UVM_HOME)/src $env(UVM_HOME)/src/uvm_macros.svh
vlog -work work +incdir+$env(UVM_HOME)/src $env(MTI_HOME)/verilog_src/questa_uvm_pkg-1.2/src/questa_uvm_pkg.sv

# FFT UVM package + TB
vlog -work work +incdir+$env(UVM_HOME)/src "../uvm/my_uvm_pkg.sv"
vlog -work work +cover +incdir+$env(UVM_HOME)/src "../uvm/my_uvm_tb.sv"

# Start UVM simulation
vsim -classdebug -coverage -voptargs="+acc" +notimingchecks -L work work.my_uvm_tb -wlf my_uvm_tb.wlf -sv_lib lib/uvm_dpi -dpicpppath /usr/bin/gcc +incdir+$env(MTI_HOME)/verilog_src/questa_uvm_pkg-1.2/src/

do fft_wave.do

onfinish stop
run -all
coverage save coverage.ucdb
coverage report -detail -cvg -output coverage_report.txt
# quit -f (commented out to stay in GUI if run interactively)
