import uvm_pkg::*;

class cordic_uvm_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(cordic_uvm_scoreboard)

    uvm_analysis_export #(cordic_uvm_transaction_out) exp_out1;
    uvm_analysis_export #(cordic_uvm_transaction_out) exp_out2;
    uvm_analysis_export #(cordic_uvm_transaction_out) exp_cmp1;
    uvm_analysis_export #(cordic_uvm_transaction_out) exp_cmp2;

    uvm_tlm_analysis_fifo #(cordic_uvm_transaction_out) fifo_out1;
    uvm_tlm_analysis_fifo #(cordic_uvm_transaction_out) fifo_out2;
    uvm_tlm_analysis_fifo #(cordic_uvm_transaction_out) fifo_cmp1;
    uvm_tlm_analysis_fifo #(cordic_uvm_transaction_out) fifo_cmp2;

    int sub_file;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        exp_out1  = new("exp_out1", this);
        exp_cmp1  = new("exp_cmp1", this);
        fifo_out1 = new("fifo_out1", this);
        fifo_cmp1 = new("fifo_cmp1", this);
        exp_out2  = new("exp_out2", this);
        exp_cmp2  = new("exp_cmp2", this);
        fifo_out2 = new("fifo_out2", this);
        fifo_cmp2 = new("fifo_cmp2", this);
        sub_file = $fopen(DUT_ERROR_RATE, "w");
    endfunction

    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        exp_out1.connect(fifo_out1.analysis_export);
        exp_cmp1.connect(fifo_cmp1.analysis_export);
        exp_out2.connect(fifo_out2.analysis_export);
        exp_cmp2.connect(fifo_cmp2.analysis_export);
    endfunction

    virtual task run_phase(uvm_phase phase);
        cordic_uvm_transaction_out txo_sin, txo_cos, txc_sin, txc_cos;
        real dut_sin, gold_sin, err_sin;
        real dut_cos, gold_cos, err_cos;
        real rad_real;
        int rad_file;
        int unsigned rad_raw;
        int n;

        rad_file = $fopen(RAD_IN_NAME, "r");
        if (!rad_file) begin
            `uvm_fatal("Cordic_SB", $sformatf("Failed to open radian file %s", RAD_IN_NAME))
        end

        forever begin
            fifo_out1.get(txo_sin);
            fifo_out2.get(txo_cos);
            fifo_cmp1.get(txc_sin);
            fifo_cmp2.get(txc_cos);
            //check against C golden model
            if (txo_sin.data != txc_sin.data) begin
                `uvm_info("Cordic_SB", $sformatf("Error in sin: %d != %d(ref)", txo_sin.data, txc_sin.data), UVM_LOW)
            end
            if (txo_cos.data != txc_cos.data) begin
                `uvm_info("Cordic_SB", $sformatf("Error in cos: %d != %d(ref)", txo_cos.data, txc_cos.data), UVM_LOW)
            end

            //dut sin and cos already match the output from C code, then we calculate the error rate
            dut_sin = $itor($signed(txo_sin.data)) / 16384.0;
            dut_cos = $itor($signed(txo_cos.data)) / 16384.0;

            // golden values from $sin / $cos
            n = $fscanf(rad_file, "%h\n", rad_raw);
            rad_real = $itor($signed(rad_raw)) / 16384.0;
            gold_sin = $sin(rad_real);
            gold_cos = $cos(rad_real);

            err_sin = dut_sin - gold_sin;
            err_cos = dut_cos - gold_cos;

            $fwrite(sub_file, "rad=%f,dut_sin=%f,gold_sin=%f,err_sin=%f,dut_cos=%f,gold_cos=%f,err_cos=%f\n",
                    rad_real, dut_sin, gold_sin, err_sin, dut_cos, gold_cos, err_cos);
        end
    endtask

    virtual function void final_phase(uvm_phase phase);
        super.final_phase(phase);
        if (sub_file) $fclose(sub_file);
    endfunction
endclass
