`ifndef __GLOBALS__
`define __GLOBALS__

// UVM Globals
localparam int CLOCK_PERIOD = 10;
localparam int DATA_WIDTH = 32;
localparam int NUM_SAMPLES = 16;

// Global coverage mask for butterfly sign combinations
// Index: {in1_pos, in2_pos, w_pos}
logic [7:0] aggregate_hit_mask = 8'b0;

`endif
