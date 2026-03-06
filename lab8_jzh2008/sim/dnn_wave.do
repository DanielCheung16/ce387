onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /my_uvm_tb/dut/clock
add wave -noupdate /my_uvm_tb/dut/reset
add wave -noupdate -expand -group top /my_uvm_tb/dut/x_in
add wave -noupdate -expand -group top -color Magenta /my_uvm_tb/dut/valid_in
add wave -noupdate -expand -group top -color Magenta -label fifo0_empty /my_uvm_tb/dut/u_fifo0/empty
add wave -noupdate -expand -group top /my_uvm_tb/dut/ready_in
add wave -noupdate -expand -group top /my_uvm_tb/dut/best_class
add wave -noupdate -expand -group top /my_uvm_tb/dut/valid_out
add wave -noupdate -expand -group layer0 /my_uvm_tb/dut/u_layer0/x
add wave -noupdate -expand -group layer0 -color Magenta /my_uvm_tb/dut/u_layer0/valid_in
add wave -noupdate -expand -group layer0 /my_uvm_tb/dut/u_layer0/ready_in
add wave -noupdate -expand -group layer0 /my_uvm_tb/dut/u_layer0/y
add wave -noupdate -expand -group layer0 /my_uvm_tb/dut/u_layer0/valid_out
add wave -noupdate -expand -group layer0 /my_uvm_tb/dut/u_layer0/ready_out
add wave -noupdate -expand -group layer0 -radix unsigned -radixshowbase 0 /my_uvm_tb/dut/u_layer0/in_count
add wave -noupdate -expand -group layer0 /my_uvm_tb/dut/u_layer0/is_last
add wave -noupdate -expand -group layer0 /my_uvm_tb/dut/u_layer0/current_weights
add wave -noupdate -expand -group layer0 /my_uvm_tb/dut/u_layer0/neuron_biases
add wave -noupdate -expand -group layer0 /my_uvm_tb/dut/u_layer0/neuron_outputs
add wave -noupdate -expand -group layer0 -color Magenta -radix binary -radixshowbase 0 /my_uvm_tb/dut/u_layer0/neuron_valids
add wave -noupdate -expand -group layer0 /my_uvm_tb/dut/u_layer0/state
add wave -noupdate -expand -group layer0 /my_uvm_tb/dut/u_layer0/out_count
add wave -noupdate -expand -group layer0 /my_uvm_tb/dut/u_layer0/out_buffer
add wave -noupdate -group layer1 /my_uvm_tb/dut/u_layer1/x
add wave -noupdate -group layer1 /my_uvm_tb/dut/u_layer1/valid_in
add wave -noupdate -group layer1 /my_uvm_tb/dut/u_layer1/ready_in
add wave -noupdate -group layer1 /my_uvm_tb/dut/u_layer1/y
add wave -noupdate -group layer1 /my_uvm_tb/dut/u_layer1/valid_out
add wave -noupdate -group layer1 /my_uvm_tb/dut/u_layer1/ready_out
add wave -noupdate -group layer1 /my_uvm_tb/dut/u_layer1/in_count
add wave -noupdate -group layer1 /my_uvm_tb/dut/u_layer1/is_last
add wave -noupdate -group layer1 /my_uvm_tb/dut/u_layer1/current_weights
add wave -noupdate -group layer1 /my_uvm_tb/dut/u_layer1/neuron_biases
add wave -noupdate -group layer1 /my_uvm_tb/dut/u_layer1/neuron_outputs
add wave -noupdate -group layer1 /my_uvm_tb/dut/u_layer1/neuron_valids
add wave -noupdate -group layer1 /my_uvm_tb/dut/u_layer1/state
add wave -noupdate -group layer1 /my_uvm_tb/dut/u_layer1/out_count
add wave -noupdate -group layer1 /my_uvm_tb/dut/u_layer1/out_buffer
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {7900 ns} 0} {{Cursor 2} {8000 ns} 0} {{Cursor 3} {8040 ns} 0} {{Cursor 4} {8110 ns} 0}
quietly wave cursor active 4
configure wave -namecolwidth 155
configure wave -valuecolwidth 91
configure wave -justifyvalue left
configure wave -signalnamewidth 1
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 0
configure wave -gridperiod 1
configure wave -griddelta 40
configure wave -timeline 0
configure wave -timelineunits ns
update
WaveRestoreZoom {8101 ns} {8258 ns}
