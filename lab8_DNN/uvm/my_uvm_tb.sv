import uvm_pkg::*;
import my_uvm_package::*;

`include "my_uvm_if.sv"

`timescale 1 ns / 1 ns

module my_uvm_tb;

    my_uvm_if vif();

    dnn_top #(
        .DATA_WIDTH(DATA_WIDTH),
        .QUANT_BITS(QUANT_BITS),
        .N_INPUTS(NUM_INPUTS)
    ) dut (
        .clock(vif.clk),
        .reset(vif.reset),
        .x_in(vif.x_in),
        .valid_in(vif.valid_in),
        .ready_in(vif.ready_in),
        .best_class(vif.best_class),
        .valid_out(vif.valid_out)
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






