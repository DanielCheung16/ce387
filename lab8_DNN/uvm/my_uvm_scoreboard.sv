import uvm_pkg::*;

`uvm_analysis_imp_decl(_output)
`uvm_analysis_imp_decl(_compare)

class my_uvm_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(my_uvm_scoreboard)

    uvm_analysis_export #(my_uvm_transaction) sb_export_output;
    uvm_analysis_export #(my_uvm_transaction) sb_export_compare;

    uvm_tlm_analysis_fifo #(my_uvm_transaction) output_fifo;
    uvm_tlm_analysis_fifo #(my_uvm_transaction) compare_fifo;

    my_uvm_transaction tx_out;
    my_uvm_transaction tx_cmp;

    int error_count = 0;
    int item_count = 0;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        tx_out    = new("tx_out");
        tx_cmp = new("tx_cmp");
    endfunction: new

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        sb_export_output    = new("sb_export_output", this);
        sb_export_compare   = new("sb_export_compare", this);

           output_fifo        = new("output_fifo", this);
        compare_fifo    = new("compare_fifo", this);
    endfunction: build_phase

    virtual function void connect_phase(uvm_phase phase);
        sb_export_output.connect(output_fifo.analysis_export);
        sb_export_compare.connect(compare_fifo.analysis_export);
    endfunction: connect_phase

    virtual task run_phase(uvm_phase phase);
        forever begin
            output_fifo.get(tx_out);
            compare_fifo.get(tx_cmp);            
            comparison();
        end
    endtask: run_phase

    virtual function void comparison();
        item_count++;
        if (tx_out.data != tx_cmp.data) begin
            error_count++;
            `uvm_error("SB_CMP", $sformatf("Mismatch in Prediction! Image #%0d | Expected Class: %0d, Got: %0d", item_count, tx_cmp.data, tx_out.data))
        end else begin
            `uvm_info("SB_CMP", $sformatf("Match! Image #%0d | Predicted Class: %0d", item_count, tx_out.data), UVM_LOW)
        end
    endfunction: comparison

    virtual function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        $display("Overall accuracy: %0d/%0d", item_count - error_count, item_count);
        `uvm_info("SB_REPORT", $sformatf("Overall accuracy: %0d/%0d", item_count - error_count, item_count), UVM_LOW);
    endfunction: report_phase
endclass: my_uvm_scoreboard
