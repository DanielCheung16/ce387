import uvm_pkg::*;


// Output monitor: pops bytes from DUT output FIFO and sends to scoreboard.
class udp_uvm_monitor_output extends uvm_monitor;
    `uvm_component_utils(udp_uvm_monitor_output)

    uvm_analysis_port#(udp_uvm_transaction) ap;
    virtual udp_uvm_if vif;
    int out_file;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        void'(uvm_config_db#(virtual udp_uvm_if)::get(this, "", "vif", vif));
        ap = new("ap", this);
        out_file = $fopen(DUT_OUT_NAME, "wb");
        if (!out_file) begin
            `uvm_fatal("UDP_MON_OUT", $sformatf("Failed to open DUT output file %s", DUT_OUT_NAME))
        end
    endfunction

    virtual task run_phase(uvm_phase phase);
        udp_uvm_transaction tx;

        // wait for reset
        @(posedge vif.reset);
        @(negedge vif.reset);

        vif.out_rd_en <= 1'b0;

        forever begin
            @(negedge vif.clock);
            if (!vif.out_empty) begin
                tx = udp_uvm_transaction::type_id::create("tx", this);
                tx.data = vif.out_dout;
                ap.write(tx);
                // write raw bytes to a debug output file
                $fwrite(out_file, "%c", vif.out_dout);
                vif.out_rd_en <= 1'b1;
            end
            else begin
                vif.out_rd_en <= 1'b0;
            end
        end
    endtask

    virtual function void final_phase(uvm_phase phase);
        super.final_phase(phase);
        if (out_file) $fclose(out_file);
    endfunction
endclass


// Compare monitor: reads bytes from golden output file in lockstep with DUT output.
// It only advances when DUT output is non-empty (same as output monitor sampling).
class udp_uvm_monitor_compare extends uvm_monitor;
    `uvm_component_utils(udp_uvm_monitor_compare)

    uvm_analysis_port#(udp_uvm_transaction) ap;
    virtual udp_uvm_if vif;
    int cmp_file;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        void'(uvm_config_db#(virtual udp_uvm_if)::get(this, "", "vif", vif));
        ap = new("ap", this);
        cmp_file = $fopen(GOLDEN_OUT_NAME, "rb");
        if (!cmp_file) begin
            `uvm_fatal("UDP_CMP", $sformatf("Failed to open golden file %s", GOLDEN_OUT_NAME))
        end
    endfunction

    virtual task run_phase(uvm_phase phase);
        udp_uvm_transaction tx;
        byte unsigned b;
        int n;

        // wait for reset
        @(posedge vif.reset);
        @(negedge vif.reset);

        forever begin
            @(negedge vif.clock);
            if (!vif.out_empty) begin
                if ($feof(cmp_file)) begin
                    `uvm_fatal("UDP_CMP", "Golden file ended before DUT output.")
                end
                n = $fread(b, cmp_file);
                if (n != 1) begin
                    `uvm_fatal("UDP_CMP", "Failed to read golden byte.")
                end
                tx = udp_uvm_transaction::type_id::create("tx_cmp", this);
                tx.data = b;
                ap.write(tx);
            end
        end
    endtask

    virtual function void final_phase(uvm_phase phase);
        super.final_phase(phase);
        $fclose(cmp_file);
    endfunction
endclass

