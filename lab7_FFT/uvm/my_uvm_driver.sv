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
        int item_count = 0;

        // wait for reset
        @(posedge vif.reset)
        @(negedge vif.reset)

        vif.in_valid <= 1'b0;
        vif.in_re <= '0;
        vif.in_im <= '0;
        @(posedge vif.clk);

        forever begin
            seq_item_port.get_next_item(tx);
            item_count++;
            `uvm_info("DRV_DBG", $sformatf("Driving item #%0d. in_ready=%b", item_count, vif.in_ready), UVM_LOW)            
            vif.in_re <= tx.re;
            vif.in_im <= tx.im;
            vif.in_valid <= 1'b1;
            
            @(posedge vif.clk);
            while (!vif.in_ready) begin
                `uvm_info("DRV_WAIT", "Waiting for in_ready...", UVM_LOW)
                @(posedge vif.clk);
            end
            
            vif.in_valid <= 1'b0;
            vif.in_re <= '0;
            vif.in_im <= '0;
            seq_item_port.item_done();
        end
    endtask: drive

endclass
