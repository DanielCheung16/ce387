
import uvm_pkg::*;
import my_uvm_package::*;

`include "my_uvm_if.sv"
`include "butterfly_monitor_mod.sv"

// Bind sign-coverage monitor to every butterfly instance in the design
bind butterfly butterfly_monitor_mod #(
    .DATA_WIDTH(DATA_WIDTH)
) bf_mon_inst (
    .clk    (clk),
    .reset  (reset),
    .in1_re (in1_re),
    .in2_re (in2_re),
    .w_re   (w_re)
);

`timescale 1 ns / 1 ns

module my_uvm_tb;

    my_uvm_if vif();

    fft_top #(
        .DATA_WIDTH(32),
        .N(NUM_SAMPLES)
    ) dut (
        .clk(vif.clk),
        .reset(vif.reset),
        .in_valid(vif.in_valid),
        .in_re(vif.in_re),
        .in_im(vif.in_im),
        .in_ready(vif.in_ready),
        .out_valid(vif.out_valid),
        .out_re(vif.out_re),
        .out_im(vif.out_im),
        .out_ready(vif.out_ready)
    );

    initial begin
        // store the vif so it can be retrieved by the driver & monitor
        uvm_resource_db#(virtual my_uvm_if)::set
            (.scope("ifs"), .name("vif"), .val(vif));

        // run the test
        run_test("my_uvm_test");        
    end

    // reset
    initial begin
        vif.clk <= 1'b1;
        vif.reset <= 1'b0;
        @(posedge vif.clk);
        vif.reset <= 1'b1;
        @(posedge vif.clk);
        vif.reset <= 1'b0;
    end

    // 10ns clock
    always
        #(CLOCK_PERIOD/2) vif.clk = ~vif.clk;
endmodule






