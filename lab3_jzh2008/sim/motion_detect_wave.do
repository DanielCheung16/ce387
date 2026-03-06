onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /motion_detect_tb/u_motion_detect_top/clock
add wave -noupdate /motion_detect_tb/u_motion_detect_top/reset
add wave -noupdate -group top /motion_detect_tb/u_motion_detect_top/back_wr_en
add wave -noupdate -group top /motion_detect_tb/u_motion_detect_top/back_din
add wave -noupdate -group top /motion_detect_tb/u_motion_detect_top/back_full
add wave -noupdate -group top /motion_detect_tb/u_motion_detect_top/origin_wr_en
add wave -noupdate -group top /motion_detect_tb/u_motion_detect_top/origin_din
add wave -noupdate -group top /motion_detect_tb/u_motion_detect_top/origin_full
add wave -noupdate -group top /motion_detect_tb/u_motion_detect_top/final_rd_en
add wave -noupdate -group top /motion_detect_tb/u_motion_detect_top/final_dout
add wave -noupdate -group top /motion_detect_tb/u_motion_detect_top/final_empty
add wave -noupdate -expand -group subtract -group control /motion_detect_tb/u_motion_detect_top/u_subtract/img_in_empty
add wave -noupdate -expand -group subtract -group control /motion_detect_tb/u_motion_detect_top/u_subtract/base_in_empty
add wave -noupdate -expand -group subtract -group control /motion_detect_tb/u_motion_detect_top/u_subtract/out_full
add wave -noupdate -expand -group subtract /motion_detect_tb/u_motion_detect_top/u_subtract/img_in_rd_en
add wave -noupdate -expand -group subtract /motion_detect_tb/u_motion_detect_top/u_subtract/img_in_dout
add wave -noupdate -expand -group subtract /motion_detect_tb/u_motion_detect_top/u_subtract/base_in_rd_en
add wave -noupdate -expand -group subtract /motion_detect_tb/u_motion_detect_top/u_subtract/base_in_dout
add wave -noupdate -expand -group subtract -color Magenta /motion_detect_tb/u_motion_detect_top/u_subtract/out_wr_en
add wave -noupdate -expand -group subtract -color Magenta /motion_detect_tb/u_motion_detect_top/u_subtract/out_din
add wave -noupdate -expand -group subtract /motion_detect_tb/u_motion_detect_top/u_subtract/state
add wave -noupdate -expand -group subtract /motion_detect_tb/u_motion_detect_top/u_subtract/next_state
add wave -noupdate -expand -group subtract -color Magenta -radix decimal /motion_detect_tb/u_motion_detect_top/u_subtract/subs_result
add wave -noupdate -expand -group subtract /motion_detect_tb/u_motion_detect_top/u_subtract/is_img_bigger
add wave -noupdate -expand -group highlight -group control2 /motion_detect_tb/u_motion_detect_top/u_highlight/sub_in_empty
add wave -noupdate -expand -group highlight -group control2 /motion_detect_tb/u_motion_detect_top/u_highlight/origin_in_empty
add wave -noupdate -expand -group highlight -group control2 /motion_detect_tb/u_motion_detect_top/u_highlight/out_full
add wave -noupdate -expand -group highlight -color Magenta /motion_detect_tb/u_motion_detect_top/u_highlight/sub_in_rd_en
add wave -noupdate -expand -group highlight -color Magenta /motion_detect_tb/u_motion_detect_top/u_highlight/sub_in_dout
add wave -noupdate -expand -group highlight /motion_detect_tb/u_motion_detect_top/u_highlight/origin_in_rd_en
add wave -noupdate -expand -group highlight /motion_detect_tb/u_motion_detect_top/u_highlight/origin_in_dout
add wave -noupdate -expand -group highlight -color Magenta /motion_detect_tb/u_motion_detect_top/u_highlight/out_wr_en
add wave -noupdate -expand -group highlight -color Magenta /motion_detect_tb/u_motion_detect_top/u_highlight/out_din
add wave -noupdate -expand -group highlight /motion_detect_tb/u_motion_detect_top/u_highlight/state
add wave -noupdate -expand -group highlight /motion_detect_tb/u_motion_detect_top/u_highlight/next_state
add wave -noupdate -expand -group highlight /motion_detect_tb/u_motion_detect_top/u_highlight/result
add wave -noupdate -expand -group highlight /motion_detect_tb/u_motion_detect_top/u_highlight/result_t0
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {3594361 ns} 0}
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
WaveRestoreZoom {3594009 ns} {3594445 ns}
