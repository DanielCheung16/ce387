import uvm_pkg::*;
import cordic_uvm_package::*;


`include "cordic_uvm_if.sv"

`timescale 1 ns / 1 ns

module cordic_uvm_tb;
    cordic_uvm_if vif();

    cordic_top #(
        .FIFO_BUFFER_SIZE(16)
    ) dut (
        .clock     (vif.clock),
        .reset     (vif.reset),
        .in_wr_en  (vif.in_wr_en),
        .in_din    (vif.in_din),
        .in_full   (vif.in_full),
        .sin_rd_en (vif.sin_rd_en),
        .sin_dout  (vif.sin_dout),
        .sin_empty (vif.sin_empty),
        .cos_rd_en (vif.cos_rd_en),
        .cos_dout  (vif.cos_dout),
        .cos_empty (vif.cos_empty)
    );

    initial begin
        // make vif visible to all UVM components
        uvm_config_db#(virtual cordic_uvm_if)::set(null, "*", "vif", vif);
        run_test("cordic_uvm_test");
    end

    initial begin
        vif.clock <= 1'b1;
        vif.reset <= 1'b0;
        @(posedge vif.clock);
        vif.reset <= 1'b1;
        @(posedge vif.clock);
        vif.reset <= 1'b0;
    end

    always #(CLOCK_PERIOD/2) vif.clock = ~vif.clock;
endmodule

