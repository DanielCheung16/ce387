setenv LMC_TIMEUNIT -9
vlib work
vmap work work

# RTL - Compile in order of dependency
vlog -work work +cover "../sv/fifo.sv"
vlog -work work +cover "../sv/neuron.sv"
vlog -work work +cover "../sv/layer.sv"
vlog -work work +cover "../sv/argmax.sv"
vlog -work work +cover "../sv/dnn_top.sv"

# UVM library
vlog -work work +incdir+$env(UVM_HOME)/src $env(UVM_HOME)/src/uvm.sv
vlog -work work +incdir+$env(UVM_HOME)/src $env(UVM_HOME)/src/uvm_macros.svh
vlog -work work +incdir+$env(UVM_HOME)/src $env(MTI_HOME)/verilog_src/questa_uvm_pkg-1.2/src/questa_uvm_pkg.sv

# DNN UVM package + TB
vlog -work work +incdir+$env(UVM_HOME)/src "../uvm/my_uvm_pkg.sv"
vlog -work work +cover +incdir+$env(UVM_HOME)/src "../uvm/my_uvm_tb.sv"

# Start UVM simulation
# Note: Weight files are now in the current directory (sim/)
vsim -batch -classdebug -coverage -voptargs="+acc" +notimingchecks -L work work.my_uvm_tb -wlf dnn_top.wlf -sv_lib lib/uvm_dpi -dpicpppath /usr/bin/gcc +incdir+$env(MTI_HOME)/verilog_src/questa_uvm_pkg-1.2/src/

# Simple wave setup (not needed for batch run but good to have)
# add wave -r sim:/my_uvm_tb/dut/*
# add wave -r sim:/my_uvm_tb/vif/*

do dnn_wave.do

onfinish stop
run -all
coverage save dnn_coverage.ucdb
coverage report -detail -cvg -output dnn_coverage_report.txt
