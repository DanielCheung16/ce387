`ifndef __CORDIC_GLOBALS__
`define __CORDIC_GLOBALS__

    // basic timing
    localparam int CLOCK_PERIOD = 10;

    // files (resolved relative to uvm/sim working directory)
    localparam string RAD_IN_NAME   = "rad.txt";
    localparam string GOLDEN_SIN_OUT_NAME = "sin_ref.txt";
    localparam string GOLDEN_COS_OUT_NAME = "cos_ref.txt";
    // optional: save DUT output stream for debugging
    localparam string DUT_SIN_OUT_NAME = "dut_sin.txt";
    localparam string DUT_COS_OUT_NAME = "dut_cos.txt";
    localparam string DUT_ERROR_RATE   = "dut_error.txt";
`endif

