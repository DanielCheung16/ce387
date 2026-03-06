import uvm_pkg::*;


// Reads data from FFT output to scoreboard
class my_uvm_monitor_output extends uvm_monitor;
    `uvm_component_utils(my_uvm_monitor_output)

    uvm_analysis_port#(my_uvm_transaction) mon_ap_output;

    virtual my_uvm_if vif;
    int out_file_re, out_file_im;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction: new

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        void'(uvm_resource_db#(virtual my_uvm_if)::read_by_name
            (.scope("ifs"), .name("vif"), .val(vif)));
        mon_ap_output = new(.name("mon_ap_output"), .parent(this));

        out_file_re = $fopen("../sim/output_re.txt", "w");
        out_file_im = $fopen("../sim/output_im.txt", "w");
    endfunction: build_phase

    virtual task run_phase(uvm_phase phase);
        my_uvm_transaction tx_out;

        // wait for reset
        @(posedge vif.reset)
        @(negedge vif.reset)

        vif.out_ready = 1'b1;

        forever begin
            @(negedge vif.clk)
            begin
                if (vif.out_valid) begin
                    tx_out = my_uvm_transaction::type_id::create(.name("tx_out"), .contxt(get_full_name()));
                    tx_out.re = vif.out_re;
                    tx_out.im = vif.out_im;
                    
                    $fwrite(out_file_re, "%h\n", tx_out.re);
                    $fwrite(out_file_im, "%h\n", tx_out.im);
                    
                    mon_ap_output.write(tx_out);
                end
            end
        end
    endtask: run_phase

    virtual function void final_phase(uvm_phase phase);
        super.final_phase(phase);
        $fclose(out_file_re);
        $fclose(out_file_im);
    endfunction: final_phase

endclass: my_uvm_monitor_output


// Reads data from compare file (C reference) to scoreboard
class my_uvm_monitor_compare extends uvm_monitor;
    `uvm_component_utils(my_uvm_monitor_compare)

    uvm_analysis_port#(my_uvm_transaction) mon_ap_compare;
    virtual my_uvm_if vif;
    int cmp_file_re, cmp_file_im;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction: new

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        void'(uvm_resource_db#(virtual my_uvm_if)::read_by_name
            (.scope("ifs"), .name("vif"), .val(vif)));
        mon_ap_compare = new(.name("mon_ap_compare"), .parent(this));

        cmp_file_re = $fopen("../sim/fft_out_real.txt", "r");
        cmp_file_im = $fopen("../sim/fft_out_imag.txt", "r");
    endfunction: build_phase

    virtual task run_phase(uvm_phase phase);
        int status;
        logic signed [31:0] val_re, val_im;
        my_uvm_transaction tx_cmp;

        // wait for reset
        @(posedge vif.reset)
        @(negedge vif.reset)

        forever begin
            @(negedge vif.clk)
            begin
                if (vif.out_valid) begin
                    tx_cmp = my_uvm_transaction::type_id::create(.name("tx_cmp"), .contxt(get_full_name()));
                    
                    status = $fscanf(cmp_file_re, "%h\n", val_re);
                    status = $fscanf(cmp_file_im, "%h\n", val_im);
                    
                    tx_cmp.re = val_re;
                    tx_cmp.im = val_im;
                    mon_ap_compare.write(tx_cmp);
                end
            end
        end
    endtask: run_phase

    virtual function void final_phase(uvm_phase phase);
        super.final_phase(phase);
        $fclose(cmp_file_re);
        $fclose(cmp_file_im);
    endfunction: final_phase

endclass: my_uvm_monitor_compare
