import uvm_pkg::*;

class cordic_uvm_env extends uvm_env;
    `uvm_component_utils(cordic_uvm_env)

    cordic_uvm_driver          drv;
    cordic_uvm_monitor_output  mon_out;
    cordic_uvm_monitor_compare mon_cmp;
    cordic_uvm_scoreboard      sb;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        drv     = cordic_uvm_driver::type_id::create("drv", this);
        mon_out = cordic_uvm_monitor_output::type_id::create("mon_out", this);
        mon_cmp = cordic_uvm_monitor_compare::type_id::create("mon_cmp", this);
        sb      = cordic_uvm_scoreboard::type_id::create("sb", this);
    endfunction

    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        mon_out.ap1.connect(sb.exp_out1);
        mon_out.ap2.connect(sb.exp_out2);
        mon_cmp.ap1.connect(sb.exp_cmp1);
        mon_cmp.ap2.connect(sb.exp_cmp2);
    endfunction
endclass

