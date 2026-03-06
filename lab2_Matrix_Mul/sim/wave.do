onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -group matmul_tb -radix hexadecimal /matmul_tb/clock
add wave -noupdate -group matmul_tb -radix hexadecimal /matmul_tb/reset
add wave -noupdate -group matmul_tb -radix hexadecimal /matmul_tb/start
add wave -noupdate -group matmul_tb -radix hexadecimal /matmul_tb/done
add wave -noupdate -group matmul_tb -radix hexadecimal /matmul_tb/x_write_done
add wave -noupdate -group matmul_tb -radix hexadecimal /matmul_tb/y_write_done
add wave -noupdate -group matmul_tb -radix hexadecimal /matmul_tb/z_read_done
add wave -noupdate -group matmul_tb -radix hexadecimal /matmul_tb/z_errors
add wave -noupdate -group matmul_tb -radix hexadecimal /matmul_tb/z_dout
add wave -noupdate -group matmul_tb -radix hexadecimal /matmul_tb/z_rd_addr
add wave -noupdate -group matmul_tb/u_matmul_top -radix hexadecimal /matmul_tb/u_matmul_top/clock
add wave -noupdate -group matmul_tb/u_matmul_top -radix hexadecimal /matmul_tb/u_matmul_top/reset
add wave -noupdate -group matmul_tb/u_matmul_top -radix hexadecimal /matmul_tb/u_matmul_top/start
add wave -noupdate -group matmul_tb/u_matmul_top -radix hexadecimal /matmul_tb/u_matmul_top/done
add wave -noupdate -group matmul_tb/u_matmul_top -radix hexadecimal /matmul_tb/u_matmul_top/z_rd_addr
add wave -noupdate -group matmul_tb/u_matmul_top -radix hexadecimal /matmul_tb/u_matmul_top/z_dout
add wave -noupdate -group matmul_tb/u_matmul_top -radix hexadecimal /matmul_tb/u_matmul_top/x_dout
add wave -noupdate -group matmul_tb/u_matmul_top -radix hexadecimal /matmul_tb/u_matmul_top/x_addr
add wave -noupdate -group matmul_tb/u_matmul_top -radix hexadecimal /matmul_tb/u_matmul_top/y_dout
add wave -noupdate -group matmul_tb/u_matmul_top -radix hexadecimal /matmul_tb/u_matmul_top/y_addr
add wave -noupdate -group matmul_tb/u_matmul_top -radix hexadecimal /matmul_tb/u_matmul_top/z_din
add wave -noupdate -group matmul_tb/u_matmul_top -radix hexadecimal /matmul_tb/u_matmul_top/z_addr
add wave -noupdate -group matmul_tb/u_matmul_top -radix hexadecimal /matmul_tb/u_matmul_top/z_wr_en
add wave -noupdate -expand -group matmul_tb/u_matmul_top/u_matmul -height 20 -radix hexadecimal /matmul_tb/u_matmul_top/u_matmul/clock
add wave -noupdate -expand -group matmul_tb/u_matmul_top/u_matmul -height 20 -radix hexadecimal /matmul_tb/u_matmul_top/u_matmul/reset
add wave -noupdate -expand -group matmul_tb/u_matmul_top/u_matmul -color Magenta -height 20 -radix unsigned /matmul_tb/u_matmul_top/u_matmul/start
add wave -noupdate -expand -group matmul_tb/u_matmul_top/u_matmul -height 20 -radix hexadecimal /matmul_tb/u_matmul_top/u_matmul/done
add wave -noupdate -expand -group matmul_tb/u_matmul_top/u_matmul -height 20 -radix hexadecimal /matmul_tb/u_matmul_top/u_matmul/x_dout
add wave -noupdate -expand -group matmul_tb/u_matmul_top/u_matmul -color Magenta -height 20 -radix unsigned /matmul_tb/u_matmul_top/u_matmul/x_addr
add wave -noupdate -expand -group matmul_tb/u_matmul_top/u_matmul -height 20 -radix hexadecimal /matmul_tb/u_matmul_top/u_matmul/y_dout
add wave -noupdate -expand -group matmul_tb/u_matmul_top/u_matmul -color Magenta -height 20 -radix unsigned /matmul_tb/u_matmul_top/u_matmul/y_addr
add wave -noupdate -expand -group matmul_tb/u_matmul_top/u_matmul -height 20 -radix hexadecimal /matmul_tb/u_matmul_top/u_matmul/z_din
add wave -noupdate -expand -group matmul_tb/u_matmul_top/u_matmul -height 20 -radix hexadecimal /matmul_tb/u_matmul_top/u_matmul/z_addr
add wave -noupdate -expand -group matmul_tb/u_matmul_top/u_matmul -height 20 -radix hexadecimal /matmul_tb/u_matmul_top/u_matmul/z_wr_en
add wave -noupdate -expand -group matmul_tb/u_matmul_top/u_matmul -height 20 -radix hexadecimal /matmul_tb/u_matmul_top/u_matmul/state
add wave -noupdate -expand -group matmul_tb/u_matmul_top/u_matmul -height 20 -radix hexadecimal /matmul_tb/u_matmul_top/u_matmul/next_state
add wave -noupdate -expand -group matmul_tb/u_matmul_top/u_matmul -height 20 -radix hexadecimal /matmul_tb/u_matmul_top/u_matmul/mul_add_result
add wave -noupdate -expand -group matmul_tb/u_matmul_top/u_matmul -height 20 -radix hexadecimal /matmul_tb/u_matmul_top/u_matmul/mul_add_result_0
add wave -noupdate -expand -group matmul_tb/u_matmul_top/u_matmul -height 20 -radix hexadecimal /matmul_tb/u_matmul_top/u_matmul/mul_add_result_1
add wave -noupdate -expand -group matmul_tb/u_matmul_top/u_matmul -height 20 -radix hexadecimal /matmul_tb/u_matmul_top/u_matmul/mul_add_result_2
add wave -noupdate -expand -group matmul_tb/u_matmul_top/u_matmul -height 20 -radix hexadecimal /matmul_tb/u_matmul_top/u_matmul/mul_add_result_3
add wave -noupdate -expand -group matmul_tb/u_matmul_top/u_matmul -radix hexadecimal /matmul_tb/u_matmul_top/u_matmul/i_cnt
add wave -noupdate -expand -group matmul_tb/u_matmul_top/u_matmul -radix hexadecimal /matmul_tb/u_matmul_top/u_matmul/j_cnt
add wave -noupdate -expand -group matmul_tb/u_matmul_top/u_matmul -group for_clear_view -radix hexadecimal /matmul_tb/u_matmul_top/u_matmul/z_din_t
add wave -noupdate -expand -group matmul_tb/u_matmul_top/u_matmul -group for_clear_view -radix hexadecimal /matmul_tb/u_matmul_top/u_matmul/z_addr_t
add wave -noupdate -expand -group matmul_tb/u_matmul_top/u_matmul -group for_clear_view -radix hexadecimal /matmul_tb/u_matmul_top/u_matmul/done_t
add wave -noupdate -expand -group matmul_tb/u_matmul_top/u_matmul -group for_clear_view -radix hexadecimal /matmul_tb/u_matmul_top/u_matmul/z_wr_en_t
add wave -noupdate -expand -group matmul_tb/u_matmul_top/u_matmul -group for_clear_view -radix hexadecimal /matmul_tb/u_matmul_top/u_matmul/i_cnt_t
add wave -noupdate -expand -group matmul_tb/u_matmul_top/u_matmul -group for_clear_view -radix hexadecimal /matmul_tb/u_matmul_top/u_matmul/j_cnt_t
add wave -noupdate -expand -group matmul_tb/u_matmul_top/u_matmul -group for_clear_view -radix hexadecimal /matmul_tb/u_matmul_top/u_matmul/mul_cnt
add wave -noupdate -expand -group matmul_tb/u_matmul_top/u_matmul -group for_clear_view -radix hexadecimal /matmul_tb/u_matmul_top/u_matmul/mul_cnt_t
add wave -noupdate -expand -group matmul_tb/u_matmul_top/u_matmul -group for_clear_view -radix hexadecimal /matmul_tb/u_matmul_top/u_matmul/i0
add wave -noupdate -expand -group matmul_tb/u_matmul_top/u_matmul -group for_clear_view -radix hexadecimal /matmul_tb/u_matmul_top/u_matmul/i1
add wave -noupdate -expand -group matmul_tb/u_matmul_top/u_matmul -group for_clear_view -radix hexadecimal /matmul_tb/u_matmul_top/u_matmul/j0
add wave -noupdate -expand -group matmul_tb/u_matmul_top/u_matmul -group for_clear_view -radix hexadecimal /matmul_tb/u_matmul_top/u_matmul/j1
add wave -noupdate -expand -group matmul_tb/u_matmul_top/u_matmul -group for_clear_view -radix hexadecimal /matmul_tb/u_matmul_top/u_matmul/is_done
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {55 ns} 0}
quietly wave cursor active 1
configure wave -namecolwidth 172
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
WaveRestoreZoom {0 ns} {99 ns}
