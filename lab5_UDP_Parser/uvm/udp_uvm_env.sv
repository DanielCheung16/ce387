import uvm_pkg::*;

class udp_uvm_env extends uvm_env;
    `uvm_component_utils(udp_uvm_env)

    udp_uvm_driver          drv;
    udp_uvm_monitor_output  mon_out;
    udp_uvm_monitor_compare mon_cmp;
    udp_uvm_scoreboard      sb;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        drv     = udp_uvm_driver::type_id::create("drv", this);
        mon_out = udp_uvm_monitor_output::type_id::create("mon_out", this);
        mon_cmp = udp_uvm_monitor_compare::type_id::create("mon_cmp", this);
        sb      = udp_uvm_scoreboard::type_id::create("sb", this);
    endfunction

    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        mon_out.ap.connect(sb.exp_out);
        mon_cmp.ap.connect(sb.exp_cmp);
    endfunction
endclass

