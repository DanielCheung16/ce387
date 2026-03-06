
setenv LMC_TIMEUNIT -9
vlib work
vmap work work

# RTL
vlog -work work "../sv/fifo.sv"
vlog -work work "../sv/fifo_ctrl.sv"
vlog -work work "../sv/udp_parser_top.sv"
vlog -work work "../sv/udp_parser.sv"

# UVM library (match existing flow)
vlog -work work +incdir+$env(UVM_HOME)/src $env(UVM_HOME)/src/uvm.sv
vlog -work work +incdir+$env(UVM_HOME)/src $env(UVM_HOME)/src/uvm_macros.svh
vlog -work work +incdir+$env(UVM_HOME)/src $env(MTI_HOME)/verilog_src/questa_uvm_pkg-1.2/src/questa_uvm_pkg.sv

# UDP UVM package + TB
vlog -work work +incdir+$env(UVM_HOME)/src "../uvm/udp_uvm_pkg.sv"
vlog -work work +incdir+$env(UVM_HOME)/src "../uvm/udp_uvm_tb.sv"

# Start UVM simulation
vsim -classdebug -voptargs=+acc +notimingchecks -L work work.udp_uvm_tb -wlf udp_uvm_tb.wlf -sv_lib lib/uvm_dpi -dpicpppath /usr/bin/gcc +incdir+$env(MTI_HOME)/verilog_src/questa_uvm_pkg-1.2/src/

do udp_parser_wave.do

run -all
#quit;

