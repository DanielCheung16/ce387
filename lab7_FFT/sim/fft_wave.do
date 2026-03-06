onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/clk}
add wave -noupdate {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/reset}
add wave -noupdate /my_uvm_tb/dut/in_valid
add wave -noupdate -color Magenta /my_uvm_tb/dut/out_valid
add wave -noupdate /my_uvm_tb/dut/out_ready
add wave -noupdate /my_uvm_tb/dut/s2p_inst/data_valid
add wave -noupdate /my_uvm_tb/dut/valid_pipe
add wave -noupdate -group butterfly0 {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/in_re}
add wave -noupdate -group butterfly0 {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/in_im}
add wave -noupdate -group butterfly0 {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/w_re}
add wave -noupdate -group butterfly0 {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/w_im}
add wave -noupdate -group butterfly0 {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/out_re}
add wave -noupdate -group butterfly0 {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/out_im}
add wave -noupdate -group butterfly0 {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/next_out_re}
add wave -noupdate -group butterfly0 {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/next_out_im}
add wave -noupdate -group no -color Violet {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/in1_re}
add wave -noupdate -group no {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/in1_im}
add wave -noupdate -group no -color Violet {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/in2_re}
add wave -noupdate -group no {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/in2_im}
add wave -noupdate -group no -color Violet {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/w_re}
add wave -noupdate -group no {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/w_im}
add wave -noupdate -group no {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/out1_re}
add wave -noupdate -group no {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/out1_im}
add wave -noupdate -group no {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/out2_re}
add wave -noupdate -group no {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/out2_im}
add wave -noupdate -group no {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/prod1}
add wave -noupdate -group no {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/prod2}
add wave -noupdate -group no {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/prod3}
add wave -noupdate -group no {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/prod4}
add wave -noupdate -group no {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/v_re}
add wave -noupdate -group no {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/v_im}
add wave -noupdate -group 0_0 {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/in1_re}
add wave -noupdate -group 0_0 {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/in1_im}
add wave -noupdate -group 0_0 {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/in2_re}
add wave -noupdate -group 0_0 {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/in2_im}
add wave -noupdate -group 0_0 {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/w_re}
add wave -noupdate -group 0_0 {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/w_im}
add wave -noupdate -group 0_0 {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/out1_re}
add wave -noupdate -group 0_0 {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/out1_im}
add wave -noupdate -group 0_0 {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/out2_re}
add wave -noupdate -group 0_0 {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/out2_im}
add wave -noupdate -group 0_0 {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/prod1}
add wave -noupdate -group 0_0 {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/prod2}
add wave -noupdate -group 0_0 {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/prod3}
add wave -noupdate -group 0_0 {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/prod4}
add wave -noupdate -group 0_0 {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/prod1_q}
add wave -noupdate -group 0_0 {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/prod2_q}
add wave -noupdate -group 0_0 {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/prod3_q}
add wave -noupdate -group 0_0 {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/prod4_q}
add wave -noupdate -group 0_0 {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/v_re}
add wave -noupdate -group 0_0 {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/v_im}
add wave -noupdate -group 0_1 {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[2]/butterfly_loop[0]/bf_inst/in1_re}
add wave -noupdate -group 0_1 {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[2]/butterfly_loop[0]/bf_inst/in1_im}
add wave -noupdate -group 0_1 {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[2]/butterfly_loop[0]/bf_inst/in2_re}
add wave -noupdate -group 0_1 {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[2]/butterfly_loop[0]/bf_inst/in2_im}
add wave -noupdate -group 0_1 {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[2]/butterfly_loop[0]/bf_inst/w_re}
add wave -noupdate -group 0_1 {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[2]/butterfly_loop[0]/bf_inst/w_im}
add wave -noupdate -group 0_1 {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[2]/butterfly_loop[0]/bf_inst/out1_re}
add wave -noupdate -group 0_1 {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[2]/butterfly_loop[0]/bf_inst/out1_im}
add wave -noupdate -group 0_1 {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[2]/butterfly_loop[0]/bf_inst/out2_re}
add wave -noupdate -group 0_1 {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[2]/butterfly_loop[0]/bf_inst/out2_im}
add wave -noupdate -group 0_1 {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[2]/butterfly_loop[0]/bf_inst/prod1}
add wave -noupdate -group 0_1 {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[2]/butterfly_loop[0]/bf_inst/prod2}
add wave -noupdate -group 0_1 {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[2]/butterfly_loop[0]/bf_inst/prod3}
add wave -noupdate -group 0_1 {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[2]/butterfly_loop[0]/bf_inst/prod4}
add wave -noupdate -group 0_1 {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[2]/butterfly_loop[0]/bf_inst/prod1_q}
add wave -noupdate -group 0_1 {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[2]/butterfly_loop[0]/bf_inst/prod2_q}
add wave -noupdate -group 0_1 {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[2]/butterfly_loop[0]/bf_inst/prod3_q}
add wave -noupdate -group 0_1 {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[2]/butterfly_loop[0]/bf_inst/prod4_q}
add wave -noupdate -group 0_1 {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[2]/butterfly_loop[0]/bf_inst/v_re}
add wave -noupdate -group 0_1 {/my_uvm_tb/dut/fft_stage_loop[0]/stage_inst/block_loop[2]/butterfly_loop[0]/bf_inst/v_im}
add wave -noupdate -group 1_0 {/my_uvm_tb/dut/fft_stage_loop[1]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/in1_re}
add wave -noupdate -group 1_0 {/my_uvm_tb/dut/fft_stage_loop[1]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/in1_im}
add wave -noupdate -group 1_0 {/my_uvm_tb/dut/fft_stage_loop[1]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/in2_re}
add wave -noupdate -group 1_0 {/my_uvm_tb/dut/fft_stage_loop[1]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/in2_im}
add wave -noupdate -group 1_0 {/my_uvm_tb/dut/fft_stage_loop[1]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/w_re}
add wave -noupdate -group 1_0 {/my_uvm_tb/dut/fft_stage_loop[1]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/w_im}
add wave -noupdate -group 1_0 {/my_uvm_tb/dut/fft_stage_loop[1]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/out1_re}
add wave -noupdate -group 1_0 {/my_uvm_tb/dut/fft_stage_loop[1]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/out1_im}
add wave -noupdate -group 1_0 {/my_uvm_tb/dut/fft_stage_loop[1]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/out2_re}
add wave -noupdate -group 1_0 {/my_uvm_tb/dut/fft_stage_loop[1]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/out2_im}
add wave -noupdate -group 1_0 {/my_uvm_tb/dut/fft_stage_loop[1]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/prod1}
add wave -noupdate -group 1_0 {/my_uvm_tb/dut/fft_stage_loop[1]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/prod2}
add wave -noupdate -group 1_0 {/my_uvm_tb/dut/fft_stage_loop[1]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/prod3}
add wave -noupdate -group 1_0 {/my_uvm_tb/dut/fft_stage_loop[1]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/prod4}
add wave -noupdate -group 1_0 {/my_uvm_tb/dut/fft_stage_loop[1]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/prod1_q}
add wave -noupdate -group 1_0 {/my_uvm_tb/dut/fft_stage_loop[1]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/prod2_q}
add wave -noupdate -group 1_0 {/my_uvm_tb/dut/fft_stage_loop[1]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/prod3_q}
add wave -noupdate -group 1_0 {/my_uvm_tb/dut/fft_stage_loop[1]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/prod4_q}
add wave -noupdate -group 1_0 {/my_uvm_tb/dut/fft_stage_loop[1]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/v_re}
add wave -noupdate -group 1_0 {/my_uvm_tb/dut/fft_stage_loop[1]/stage_inst/block_loop[0]/butterfly_loop[0]/bf_inst/v_im}
add wave -noupdate -group 1_1 {/my_uvm_tb/dut/fft_stage_loop[1]/stage_inst/block_loop[0]/butterfly_loop[1]/bf_inst/in1_re}
add wave -noupdate -group 1_1 {/my_uvm_tb/dut/fft_stage_loop[1]/stage_inst/block_loop[0]/butterfly_loop[1]/bf_inst/in1_im}
add wave -noupdate -group 1_1 {/my_uvm_tb/dut/fft_stage_loop[1]/stage_inst/block_loop[0]/butterfly_loop[1]/bf_inst/in2_re}
add wave -noupdate -group 1_1 {/my_uvm_tb/dut/fft_stage_loop[1]/stage_inst/block_loop[0]/butterfly_loop[1]/bf_inst/in2_im}
add wave -noupdate -group 1_1 {/my_uvm_tb/dut/fft_stage_loop[1]/stage_inst/block_loop[0]/butterfly_loop[1]/bf_inst/w_re}
add wave -noupdate -group 1_1 {/my_uvm_tb/dut/fft_stage_loop[1]/stage_inst/block_loop[0]/butterfly_loop[1]/bf_inst/w_im}
add wave -noupdate -group 1_1 {/my_uvm_tb/dut/fft_stage_loop[1]/stage_inst/block_loop[0]/butterfly_loop[1]/bf_inst/out1_re}
add wave -noupdate -group 1_1 {/my_uvm_tb/dut/fft_stage_loop[1]/stage_inst/block_loop[0]/butterfly_loop[1]/bf_inst/out1_im}
add wave -noupdate -group 1_1 {/my_uvm_tb/dut/fft_stage_loop[1]/stage_inst/block_loop[0]/butterfly_loop[1]/bf_inst/out2_re}
add wave -noupdate -group 1_1 {/my_uvm_tb/dut/fft_stage_loop[1]/stage_inst/block_loop[0]/butterfly_loop[1]/bf_inst/out2_im}
add wave -noupdate -group 1_1 {/my_uvm_tb/dut/fft_stage_loop[1]/stage_inst/block_loop[0]/butterfly_loop[1]/bf_inst/prod1}
add wave -noupdate -group 1_1 {/my_uvm_tb/dut/fft_stage_loop[1]/stage_inst/block_loop[0]/butterfly_loop[1]/bf_inst/prod2}
add wave -noupdate -group 1_1 {/my_uvm_tb/dut/fft_stage_loop[1]/stage_inst/block_loop[0]/butterfly_loop[1]/bf_inst/prod3}
add wave -noupdate -group 1_1 {/my_uvm_tb/dut/fft_stage_loop[1]/stage_inst/block_loop[0]/butterfly_loop[1]/bf_inst/prod4}
add wave -noupdate -group 1_1 {/my_uvm_tb/dut/fft_stage_loop[1]/stage_inst/block_loop[0]/butterfly_loop[1]/bf_inst/prod1_q}
add wave -noupdate -group 1_1 {/my_uvm_tb/dut/fft_stage_loop[1]/stage_inst/block_loop[0]/butterfly_loop[1]/bf_inst/prod2_q}
add wave -noupdate -group 1_1 {/my_uvm_tb/dut/fft_stage_loop[1]/stage_inst/block_loop[0]/butterfly_loop[1]/bf_inst/prod3_q}
add wave -noupdate -group 1_1 {/my_uvm_tb/dut/fft_stage_loop[1]/stage_inst/block_loop[0]/butterfly_loop[1]/bf_inst/prod4_q}
add wave -noupdate -group 1_1 {/my_uvm_tb/dut/fft_stage_loop[1]/stage_inst/block_loop[0]/butterfly_loop[1]/bf_inst/v_re}
add wave -noupdate -group 1_1 {/my_uvm_tb/dut/fft_stage_loop[1]/stage_inst/block_loop[0]/butterfly_loop[1]/bf_inst/v_im}
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 2} {370 ns} 0} {{Cursor 3} {282 ns} 0}
quietly wave cursor active 2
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
WaveRestoreZoom {0 ns} {1024 ns}
