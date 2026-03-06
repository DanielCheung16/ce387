onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /udp_uvm_tb/dut/u_udp_parser/clock
add wave -noupdate /udp_uvm_tb/dut/u_udp_parser/reset
add wave -noupdate -expand -group ports /udp_uvm_tb/dut/u_udp_parser/in_rd_en
add wave -noupdate -expand -group ports /udp_uvm_tb/dut/u_udp_parser/in_empty
add wave -noupdate -expand -group ports -color Magenta /udp_uvm_tb/dut/u_udp_parser/in_rd_sof
add wave -noupdate -expand -group ports -color Magenta /udp_uvm_tb/dut/u_udp_parser/in_rd_eof
add wave -noupdate -expand -group ports /udp_uvm_tb/dut/u_udp_parser/in_dout
add wave -noupdate -expand -group ports /udp_uvm_tb/dut/u_udp_parser/out_wr_en
add wave -noupdate -expand -group ports /udp_uvm_tb/dut/u_udp_parser/out_wr_sof
add wave -noupdate -expand -group ports /udp_uvm_tb/dut/u_udp_parser/out_wr_eof
add wave -noupdate -expand -group ports /udp_uvm_tb/dut/u_udp_parser/out_din
add wave -noupdate -expand -group ports /udp_uvm_tb/dut/u_udp_parser/out_full
add wave -noupdate /udp_uvm_tb/dut/u_udp_parser/state
add wave -noupdate /udp_uvm_tb/dut/u_udp_parser/next_state
add wave -noupdate -radix unsigned /udp_uvm_tb/dut/u_udp_parser/byte_cnt
add wave -noupdate /udp_uvm_tb/dut/u_udp_parser/eth_protocol
add wave -noupdate -group IP /udp_uvm_tb/dut/u_udp_parser/ip_version_reg
add wave -noupdate -group IP /udp_uvm_tb/dut/u_udp_parser/ip_length
add wave -noupdate -group IP /udp_uvm_tb/dut/u_udp_parser/ip_protocol
add wave -noupdate -group IP /udp_uvm_tb/dut/u_udp_parser/ip_src_addr
add wave -noupdate -group IP /udp_uvm_tb/dut/u_udp_parser/ip_dst_addr
add wave -noupdate -expand -group UDP /udp_uvm_tb/dut/u_udp_parser/udp_src_port
add wave -noupdate -expand -group UDP /udp_uvm_tb/dut/u_udp_parser/udp_dst_port
add wave -noupdate -expand -group UDP /udp_uvm_tb/dut/u_udp_parser/udp_length
add wave -noupdate -expand -group UDP -color Magenta /udp_uvm_tb/dut/u_udp_parser/udp_checksum
add wave -noupdate /udp_uvm_tb/dut/u_udp_parser/udp_data_length
add wave -noupdate -radix unsigned /udp_uvm_tb/dut/u_udp_parser/udp_data_cnt
add wave -noupdate /udp_uvm_tb/dut/u_udp_parser/udp_data
add wave -noupdate /udp_uvm_tb/dut/u_udp_parser/sum_c
add wave -noupdate /udp_uvm_tb/dut/u_udp_parser/sum
add wave -noupdate /udp_uvm_tb/dut/u_udp_parser/checksum_ok
add wave -noupdate /udp_uvm_tb/dut/u_udp_parser/is_odd_c
add wave -noupdate -group tmp_fifo /udp_uvm_tb/dut/u_udp_parser/tmp_full
add wave -noupdate -group tmp_fifo /udp_uvm_tb/dut/u_udp_parser/tmp_empty
add wave -noupdate -group tmp_fifo /udp_uvm_tb/dut/u_udp_parser/tmp_dout
add wave -noupdate -group tmp_fifo /udp_uvm_tb/dut/u_udp_parser/tmp_wr_en
add wave -noupdate -group tmp_fifo /udp_uvm_tb/dut/u_udp_parser/tmp_rd_en
add wave -noupdate -group tmp_fifo /udp_uvm_tb/dut/u_udp_parser/tmp_rst
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {30 ns} 0} {{Cursor 6} {10787 ns} 0}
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
WaveRestoreZoom {10648 ns} {10852 ns}
