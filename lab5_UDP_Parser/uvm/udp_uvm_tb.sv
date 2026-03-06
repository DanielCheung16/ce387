import uvm_pkg::*;
import udp_uvm_package::*;


`include "udp_uvm_if.sv"

`timescale 1 ns / 1 ns

module udp_uvm_tb;
    udp_uvm_if vif();

    udp_parser_top #(
        .DATA_WIDTH(8),
        .FIFO_BUFFER_SIZE(32)
    ) dut (
        .clock     (vif.clock),
        .reset     (vif.reset),
        .in_wr_en  (vif.in_wr_en),
        .in_wr_sof (vif.in_wr_sof),
        .in_wr_eof (vif.in_wr_eof),
        .in_din    (vif.in_din),
        .in_full   (vif.in_full),
        .out_rd_en (vif.out_rd_en),
        .out_rd_sof(vif.out_rd_sof),
        .out_rd_eof(vif.out_rd_eof),
        .out_dout  (vif.out_dout),
        .out_empty (vif.out_empty)
    );

    initial begin
        // make vif visible to all UVM components
        uvm_config_db#(virtual udp_uvm_if)::set(null, "*", "vif", vif);
        run_test("udp_uvm_test");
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

