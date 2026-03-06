import uvm_pkg::*;

class udp_uvm_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(udp_uvm_scoreboard)

    uvm_analysis_export #(udp_uvm_transaction) exp_out;
    uvm_analysis_export #(udp_uvm_transaction) exp_cmp;

    uvm_tlm_analysis_fifo #(udp_uvm_transaction) fifo_out;
    uvm_tlm_analysis_fifo #(udp_uvm_transaction) fifo_cmp;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        exp_out  = new("exp_out", this);
        exp_cmp  = new("exp_cmp", this);
        fifo_out = new("fifo_out", this);
        fifo_cmp = new("fifo_cmp", this);
    endfunction

    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        exp_out.connect(fifo_out.analysis_export);
        exp_cmp.connect(fifo_cmp.analysis_export);
    endfunction

    virtual task run_phase(uvm_phase phase);
        udp_uvm_transaction txo, txc;
        forever begin
            fifo_out.get(txo);
            fifo_cmp.get(txc);
            if (txo.data !== txc.data) begin
                `uvm_fatal("UDP_SB", $sformatf("Mismatch: got 0x%02x expected 0x%02x", txo.data, txc.data))
            end
        end
    endtask
endclass

