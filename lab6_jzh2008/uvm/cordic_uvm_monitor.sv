import uvm_pkg::*;


// Output monitor: reads DUT output FIFOs and sends to scoreboard.
class cordic_uvm_monitor_output extends uvm_monitor;
    `uvm_component_utils(cordic_uvm_monitor_output)

    uvm_analysis_port#(cordic_uvm_transaction_out) ap1;
    uvm_analysis_port#(cordic_uvm_transaction_out) ap2;
    virtual cordic_uvm_if vif;
    int out_file1, out_file2;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        void'(uvm_config_db#(virtual cordic_uvm_if)::get(this, "", "vif", vif));
        ap1 = new("ap1", this);
        ap2 = new("ap2", this);
        out_file1 = $fopen(DUT_SIN_OUT_NAME, "w");
        out_file2 = $fopen(DUT_COS_OUT_NAME, "w");
        if (!out_file1|!out_file2) begin
            `uvm_fatal("Cordic_MON_OUT", $sformatf("Failed to open DUT output file %s or %s", DUT_SIN_OUT_NAME, DUT_COS_OUT_NAME))
        end
    endfunction

    virtual task run_phase(uvm_phase phase);
        cordic_uvm_transaction_out tx1, tx2;

        // wait for reset
        @(posedge vif.reset);
        @(negedge vif.reset);

        vif.sin_rd_en <= 1'b0;
        vif.cos_rd_en <= 1'b0;

        forever begin
            @(negedge vif.clock);
            if (!vif.sin_empty && !vif.cos_empty) begin
                tx1 = cordic_uvm_transaction_out::type_id::create("tx1", this);
                tx1.data = vif.sin_dout;
                tx2 = cordic_uvm_transaction_out::type_id::create("tx2", this);
                tx2.data = vif.cos_dout;
                ap1.write(tx1);
                ap2.write(tx2);
                // write to debug output file (hex text)
                $fwrite(out_file1, "%04h\n", vif.sin_dout);
                $fwrite(out_file2, "%04h\n", vif.cos_dout);
                vif.sin_rd_en <= 1'b1;
                vif.cos_rd_en <= 1'b1;
            end
            else begin
                vif.sin_rd_en <= 1'b0;
                vif.cos_rd_en <= 1'b0;
            end
        end
    endtask

    virtual function void final_phase(uvm_phase phase);
        super.final_phase(phase);
        if (out_file1) $fclose(out_file1);
        if (out_file2) $fclose(out_file2);
    endfunction
endclass

// Compare monitor: reads golden reference files and sends to scoreboard.
class cordic_uvm_monitor_compare extends uvm_monitor;
    `uvm_component_utils(cordic_uvm_monitor_compare)

    uvm_analysis_port#(cordic_uvm_transaction_out) ap1;
    uvm_analysis_port#(cordic_uvm_transaction_out) ap2;
    virtual cordic_uvm_if vif;
    int cmp_file1, cmp_file2;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        void'(uvm_config_db#(virtual cordic_uvm_if)::get(this, "", "vif", vif));
        ap1 = new("ap1", this);
        ap2 = new("ap2", this);
        cmp_file1 = $fopen(GOLDEN_SIN_OUT_NAME, "r");
        cmp_file2 = $fopen(GOLDEN_COS_OUT_NAME, "r");
        if (!cmp_file1|!cmp_file2) begin
            `uvm_fatal("Cordic_MON_CMP", $sformatf("Failed to open Reference file %s or %s", GOLDEN_SIN_OUT_NAME, GOLDEN_COS_OUT_NAME))
        end
    endfunction

    virtual task run_phase(uvm_phase phase);
        cordic_uvm_transaction_out tx1;
        cordic_uvm_transaction_out tx2;
        shortint unsigned s1, s2;
        int n1, n2;

        // wait for reset
        @(posedge vif.reset);
        @(negedge vif.reset);

        forever begin
            @(negedge vif.clock);
            if (!vif.sin_empty && !vif.cos_empty) begin
                if ($feof(cmp_file1)) begin
                    `uvm_fatal("Cordic_MON_CMP", "Golden file ended before DUT output.")
                end
                n1 = $fscanf(cmp_file1, "%h\n", s1);
                n2 = $fscanf(cmp_file2, "%h\n", s2);
                if (n1 != 1 || n2 != 1) begin
                    `uvm_fatal("Cordic_MON_CMP", "Failed to read golden value.")
                end
                tx1 = cordic_uvm_transaction_out::type_id::create("tx1_sin", this);
                tx2 = cordic_uvm_transaction_out::type_id::create("tx2_cos", this);
                tx1.data = s1;
                tx2.data = s2;
                ap1.write(tx1);
                ap2.write(tx2);
            end
        end
    endtask

    virtual function void final_phase(uvm_phase phase);
        super.final_phase(phase);
        $fclose(cmp_file1);
        $fclose(cmp_file2);
    endfunction
endclass
