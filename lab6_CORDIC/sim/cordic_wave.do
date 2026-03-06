onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /cordic_uvm_tb/dut/u_cordic/clock
add wave -noupdate /cordic_uvm_tb/dut/u_cordic/reset
add wave -noupdate /cordic_uvm_tb/dut/u_cordic/in_rd_en
add wave -noupdate /cordic_uvm_tb/dut/u_cordic/in_empty
add wave -noupdate /cordic_uvm_tb/dut/u_cordic/in_dout
add wave -noupdate /cordic_uvm_tb/dut/u_cordic/out_wr_en
add wave -noupdate /cordic_uvm_tb/dut/u_cordic/sin_out
add wave -noupdate /cordic_uvm_tb/dut/u_cordic/cos_out
add wave -noupdate /cordic_uvm_tb/dut/u_cordic/out_full
add wave -noupdate /cordic_uvm_tb/dut/u_cordic/x
add wave -noupdate /cordic_uvm_tb/dut/u_cordic/y
add wave -noupdate /cordic_uvm_tb/dut/u_cordic/z
add wave -noupdate /cordic_uvm_tb/dut/u_cordic/r
add wave -noupdate /cordic_uvm_tb/dut/u_cordic/x_c
add wave -noupdate /cordic_uvm_tb/dut/u_cordic/y_c
add wave -noupdate /cordic_uvm_tb/dut/u_cordic/r_c
add wave -noupdate /cordic_uvm_tb/dut/u_cordic/emptyn_r
add wave -noupdate /cordic_uvm_tb/dut/u_cordic/is_neg
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {7430 ns} 0} {{Cursor 2} {220 ns} 0} {{Cursor 3} {30 ns} 0}
quietly wave cursor active 1
configure wave -namecolwidth 150
configure wave -valuecolwidth 100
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
WaveRestoreZoom {7357 ns} {7481 ns}
