import uvm_pkg::*;


class cordic_uvm_driver extends uvm_component;
    `uvm_component_utils(cordic_uvm_driver)

    virtual cordic_uvm_if vif;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        void'(uvm_config_db#(virtual cordic_uvm_if)::get(this, "", "vif", vif));
    endfunction

    virtual task run_phase(uvm_phase phase);
        int in_file;
        int n;
        int unsigned cycle_cnt;
        int unsigned rad;

        // extend sim a bit after we finish driving


        phase.raise_objection(this);
        cycle_cnt = 0;
        // wait for reset
        @(posedge vif.reset);
        @(negedge vif.reset);

        vif.in_wr_en  <= 1'b0;
        vif.in_din    <= 32'h0;

        in_file = $fopen(RAD_IN_NAME, "rb");
        if (!in_file) begin
            `uvm_fatal("Cordic_DRV", $sformatf("Failed to open radian file %s", RAD_IN_NAME))
        end

        // loop sending radian
        while (!$feof(in_file)) begin
            @(negedge vif.clock);
            if(!vif.in_full) begin
                n = $fscanf(in_file, "%h\n", rad);
                if (n != 1) break;
                vif.in_wr_en <= 1'b1;
                vif.in_din <= rad;
            end else begin
                vif.in_wr_en <= 1'b0;
            end

            cycle_cnt++;
        end
        @(negedge vif.clock);
        vif.in_wr_en <= 1'b0;

        $fclose(in_file);
        `uvm_info("Cordic_DRV", "Finished streaming radian.", UVM_LOW)

        // Wait for the last packet to be processed
        // while(!vif.out_rd_eof) begin
        //     @(posedge vif.clock);
        //     cycle_cnt++;
        // end
        #(CLOCK_PERIOD*100);
        @(posedge vif.clock);

        `uvm_info("Cordic_DRV", $sformatf("\nTotal cycles: %d\n", cycle_cnt+18), UVM_LOW)//18 is the pipeline drain latency

        phase.drop_objection(this);
    endtask
endclass

