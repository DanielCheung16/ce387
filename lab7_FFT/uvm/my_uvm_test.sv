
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

        // notify that run_phase has started
        // NOTE: simulation terminates once all objections are dropped
        phase.raise_objection(.obj(this));

        // Get virtual interface for monitoring out_valid
        void'(uvm_resource_db#(virtual my_uvm_if)::read_by_name
            (.scope("ifs"), .name("vif"), .val(vif)));

        seq = my_uvm_sequence::type_id::create(.name("seq"), .contxt(get_full_name()));
        seq.start(env.agent.seqr);

        // Wait for out_valid to go high (FFT output starting)
        @(posedge vif.out_valid);
        // Wait for out_valid to go low (all output samples sent)
        @(negedge vif.out_valid);
        // Wait 2 more clock cycles for safety
        repeat(2) @(posedge vif.clk);

        // notify that run_phase has completed
        phase.drop_objection(.obj(this));
    endtask: run_phase

    virtual function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        $display("\n========================================================");
        $display("       BUTTERFLY INPUT SIGN COVERAGE SUMMARY");
        $display("========================================================");
        $display("| in1 | in2 |  W  | Combination ID |    Status     |");
        $display("|-----|-----|-----|----------------|---------------|");
        print_cov_line(3'b111, "POS, POS, POS");
        print_cov_line(3'b110, "POS, POS, NEG");
        print_cov_line(3'b101, "POS, NEG, POS");
        print_cov_line(3'b100, "POS, NEG, NEG");
        print_cov_line(3'b011, "NEG, POS, POS");
        print_cov_line(3'b010, "NEG, POS, NEG");
        print_cov_line(3'b001, "NEG, NEG, POS");
        print_cov_line(3'b000, "NEG, NEG, NEG");
        $display("========================================================\n");
    endfunction: report_phase

    function void print_cov_line(logic [2:0] idx, string desc);
        string status;
        status = my_uvm_package::aggregate_hit_mask[idx] ? "[ HIT ]" : "[ MISS ]";
        $display("| %c | %c | %c | %-14s | %-13s |", 
                 (idx[2] ? "+" : "-"), (idx[1] ? "+" : "-"), (idx[0] ? "+" : "-"),
                 desc, status);
    endfunction

endclass: my_uvm_test
