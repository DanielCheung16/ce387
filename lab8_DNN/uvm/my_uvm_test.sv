import uvm_pkg::*;

class my_uvm_test extends uvm_test;

    `uvm_component_utils(my_uvm_test)

    my_uvm_env env;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction: new

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = my_uvm_env::type_id::create(.name("env"), .parent(this));
    endfunction: build_phase

    virtual function void end_of_elaboration_phase(uvm_phase phase);
        uvm_top.print_topology();
    endfunction: end_of_elaboration_phase

    virtual task run_phase(uvm_phase phase);
        my_uvm_sequence seq;
        virtual my_uvm_if vif;
        int count = 0;

        // notify that run_phase has started
        phase.raise_objection(.obj(this));

        // Get virtual interface
        void'(uvm_resource_db#(virtual my_uvm_if)::read_by_name
            (.scope("ifs"), .name("vif"), .val(vif)));

        seq = my_uvm_sequence::type_id::create(.name("seq"), .contxt(get_full_name()));
        
        `uvm_info("TEST", "Starting DNN Sequence...", UVM_LOW);
        
        fork
            seq.start(env.agent.seqr);
            begin
                @(posedge vif.valid_in);
                fork
                    forever begin
                        @(posedge vif.clk);
                        count++;
                    end
                    begin
                        @(posedge vif.valid_out);
                        @(negedge vif.valid_out);
                    end
                join_any
                disable fork;
            end
        join

        // Print clock count
        `uvm_info("TEST", $sformatf("clock count = %0d", count), UVM_LOW);

        // Wait 10 more clock cycles for any pending logic
        repeat(10) @(posedge vif.clk);

        // notify that run_phase has completed
        phase.drop_objection(.obj(this));
    endtask: run_phase

    virtual function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        $display("\n========================================================");
        $display("          DNN INFERENCE TEST COMPLETED");
        $display("========================================================\n");
    endfunction: report_phase

endclass: my_uvm_test
