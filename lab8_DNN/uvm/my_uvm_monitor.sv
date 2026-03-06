import uvm_pkg::*;

// Reads predicted class from DNN output to scoreboard
class my_uvm_monitor_output extends uvm_monitor;
    `uvm_component_utils(my_uvm_monitor_output)

    uvm_analysis_port#(my_uvm_transaction) mon_ap_output;

    virtual my_uvm_if vif;
    int out_file;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction: new

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        void'(uvm_resource_db#(virtual my_uvm_if)::read_by_name
            (.scope("ifs"), .name("vif"), .val(vif)));
        mon_ap_output = new(.name("mon_ap_output"), .parent(this));

        out_file = $fopen("dnn_output.txt", "w");
    endfunction: build_phase

    virtual task run_phase(uvm_phase phase);
        my_uvm_transaction tx_out;

        // wait for reset
        @(posedge vif.reset)
        @(negedge vif.reset)

        forever begin
            @(posedge vif.clk)
            begin
                if (vif.valid_out) begin
                    tx_out = my_uvm_transaction::type_id::create(.name("tx_out"), .contxt(get_full_name()));
                    tx_out.data = vif.best_class;
                    
                    $fwrite(out_file, "%0d\n", tx_out.data);
                    `uvm_info("MON_OUT", $sformatf("Captured Predicted Class: %0d", tx_out.data), UVM_LOW);
                    
                    mon_ap_output.write(tx_out);
                end
            end
        end
    endtask: run_phase

    virtual function void final_phase(uvm_phase phase);
        super.final_phase(phase);
        $fclose(out_file);
    endfunction: final_phase

endclass: my_uvm_monitor_output


// Reads true labels from y_test.txt to scoreboard
class my_uvm_monitor_compare extends uvm_monitor;
    `uvm_component_utils(my_uvm_monitor_compare)

    uvm_analysis_port#(my_uvm_transaction) mon_ap_compare;
    virtual my_uvm_if vif;
    int cmp_file;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction: new

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        void'(uvm_resource_db#(virtual my_uvm_if)::read_by_name
            (.scope("ifs"), .name("vif"), .val(vif)));
        mon_ap_compare = new(.name("mon_ap_compare"), .parent(this));

        cmp_file = $fopen("../source/y_test.txt", "r");
        if (!cmp_file) begin
            `uvm_fatal("MON_CMP", "Failed to open y_test.txt");
        end
    endfunction: build_phase

    virtual task run_phase(uvm_phase phase);
        int status;
        logic [31:0] val;
        my_uvm_transaction tx_cmp;

        // wait for reset
        @(posedge vif.reset)
        @(negedge vif.reset)

        forever begin
            @(posedge vif.clk)
            begin
                if (vif.valid_out) begin
                    tx_cmp = my_uvm_transaction::type_id::create(.name("tx_cmp"), .contxt(get_full_name()));
                    
                    status = $fscanf(cmp_file, "%d\n", val);
                    if (status != 1) begin
                        `uvm_error("MON_CMP", "Reached EOF in y_test.txt unexpectedly");
                        break;
                    end
                    
                    tx_cmp.data = val;
                    `uvm_info("MON_CMP", $sformatf("Captured True Label: %0d", tx_cmp.data), UVM_LOW);
                    mon_ap_compare.write(tx_cmp);
                end
            end
        end
    endtask: run_phase

    virtual function void final_phase(uvm_phase phase);
        super.final_phase(phase);
        $fclose(cmp_file);
    endfunction: final_phase

endclass: my_uvm_monitor_compare
