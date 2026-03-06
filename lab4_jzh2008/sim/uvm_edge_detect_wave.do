onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -group top /my_uvm_tb/u_edge_detect_top/clock
add wave -noupdate -group top /my_uvm_tb/u_edge_detect_top/reset
add wave -noupdate -group top /my_uvm_tb/u_edge_detect_top/origin_wr_en
add wave -noupdate -group top /my_uvm_tb/u_edge_detect_top/origin_din
add wave -noupdate -group top /my_uvm_tb/u_edge_detect_top/origin_full
add wave -noupdate -group top /my_uvm_tb/u_edge_detect_top/final_rd_en
add wave -noupdate -group top /my_uvm_tb/u_edge_detect_top/final_dout
add wave -noupdate -group top /my_uvm_tb/u_edge_detect_top/final_empty
add wave -noupdate -group top /my_uvm_tb/u_edge_detect_top/rd_en_origin
add wave -noupdate -group top /my_uvm_tb/u_edge_detect_top/empty_origin
add wave -noupdate -group top /my_uvm_tb/u_edge_detect_top/dout_origin
add wave -noupdate -group top /my_uvm_tb/u_edge_detect_top/wr_en_sobel
add wave -noupdate -group top /my_uvm_tb/u_edge_detect_top/full_sobel
add wave -noupdate -group top /my_uvm_tb/u_edge_detect_top/din_sobel
add wave -noupdate -group top /my_uvm_tb/u_edge_detect_top/rd_en_sobel
add wave -noupdate -group top /my_uvm_tb/u_edge_detect_top/empty_sobel
add wave -noupdate -group top /my_uvm_tb/u_edge_detect_top/dout_sobel
add wave -noupdate -group top /my_uvm_tb/u_edge_detect_top/wr_en_finial
add wave -noupdate -group top /my_uvm_tb/u_edge_detect_top/full_finial
add wave -noupdate -group top /my_uvm_tb/u_edge_detect_top/din_finial
add wave -noupdate -expand -group sobel /my_uvm_tb/u_edge_detect_top/u_sobel/clock
add wave -noupdate -expand -group sobel /my_uvm_tb/u_edge_detect_top/u_sobel/reset
add wave -noupdate -expand -group sobel /my_uvm_tb/u_edge_detect_top/u_sobel/in_rd_en
add wave -noupdate -expand -group sobel /my_uvm_tb/u_edge_detect_top/u_sobel/in_empty
add wave -noupdate -expand -group sobel /my_uvm_tb/u_edge_detect_top/u_sobel/in_dout
add wave -noupdate -expand -group sobel -color Magenta /my_uvm_tb/u_edge_detect_top/u_sobel/out_wr_en
add wave -noupdate -expand -group sobel /my_uvm_tb/u_edge_detect_top/u_sobel/out_full
add wave -noupdate -expand -group sobel /my_uvm_tb/u_edge_detect_top/u_sobel/out_din
add wave -noupdate -expand -group sobel -expand -group state /my_uvm_tb/u_edge_detect_top/u_sobel/state
add wave -noupdate -expand -group sobel -expand -group state /my_uvm_tb/u_edge_detect_top/u_sobel/next_state
add wave -noupdate -expand -group sobel -expand -group index&filter -color Magenta /my_uvm_tb/u_edge_detect_top/u_sobel/x_index
add wave -noupdate -expand -group sobel -expand -group index&filter -color Magenta /my_uvm_tb/u_edge_detect_top/u_sobel/y_index
add wave -noupdate -expand -group sobel -expand -group index&filter /my_uvm_tb/u_edge_detect_top/u_sobel/dout0
add wave -noupdate -expand -group sobel -expand -group index&filter /my_uvm_tb/u_edge_detect_top/u_sobel/dout1
add wave -noupdate -expand -group sobel -expand -group index&filter /my_uvm_tb/u_edge_detect_top/u_sobel/dout2
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {40122 ns} 0}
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
WaveRestoreZoom {40085 ns} {40211 ns}
