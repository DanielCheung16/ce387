import uvm_pkg::*;

class udp_uvm_test extends uvm_test;
    `uvm_component_utils(udp_uvm_test)

    udp_uvm_env env;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = udp_uvm_env::type_id::create("env", this);
    endfunction

    virtual function void end_of_elaboration_phase(uvm_phase phase);
        uvm_top.print_topology();
    endfunction
endclass

