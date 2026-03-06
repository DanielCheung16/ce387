import uvm_pkg::*;

class my_uvm_driver extends uvm_driver#(my_uvm_transaction);

    `uvm_component_utils(my_uvm_driver)

    virtual my_uvm_if vif;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction: new

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        void'(uvm_resource_db#(virtual my_uvm_if)::read_by_name
            (.scope("ifs"), .name("vif"), .val(vif)));
    endfunction: build_phase

    virtual task run_phase(uvm_phase phase);
        drive();
    endtask: run_phase

    virtual task drive();
        my_uvm_transaction tx;

        // wait for reset
        @(posedge vif.reset)
        @(negedge vif.reset)

        vif.valid_in <= 1'b0;
        vif.x_in <= '0;
        @(posedge vif.clk);

        forever begin
            seq_item_port.get_next_item(tx);
            
            // Drive data continuously without gaps
            vif.x_in <= tx.data;
            vif.valid_in <= 1'b1;
            
            @(posedge vif.clk);
            // No need to de-assert valid_in between samples
            // for streaming architecture
            
            seq_item_port.item_done();
        end
    endtask: drive

endclass
