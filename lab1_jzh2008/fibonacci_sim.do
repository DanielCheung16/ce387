#setenv LMC_TIMEUNIT -9
vlib work
#the file from lower to upper 
vlog -sv fibonacci.sv fibonacci_tb.sv 

#-voptargs=+acc:Enable signal visibility,-c:no GUI, -wlf: way to save waveform
# question about the ram script?1:-noupdate if for what?
vsim -classdebug -voptargs=+acc work.fibonacci_tb

add wave -noupdate -group fibonacci_group
add wave -noupdate -group fibonacci_group -position insertpoint -radix hexadecimal sim:/fibonacci_tb/fib/* 
configure wave -signalnamewidth 1 

# run simulation until hit $finish
run -all