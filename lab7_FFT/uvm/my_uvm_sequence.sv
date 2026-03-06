import uvm_pkg::*;


class my_uvm_transaction extends uvm_sequence_item;
    logic signed [31:0] re;
    logic signed [31:0] im;

    function new(string name = "");
        super.new(name);
    endfunction: new

    `uvm_object_utils_begin(my_uvm_transaction)
        `uvm_field_int(re, UVM_ALL_ON)
        `uvm_field_int(im, UVM_ALL_ON)
    `uvm_object_utils_end
endclass: my_uvm_transaction


class my_uvm_sequence extends uvm_sequence#(my_uvm_transaction);
    `uvm_object_utils(my_uvm_sequence)

    function new(string name = "");
        super.new(name);
    endfunction: new

    task body();        
        my_uvm_transaction tx;
        int f_re, f_im;
        int status;
        logic signed [31:0] val_re, val_im;

        `uvm_info("SEQ_RUN", "Loading FFT input samples...", UVM_LOW);

        f_re = $fopen("../sim/fft_in_real.txt", "r");
        f_im = $fopen("../sim/fft_in_imag.txt", "r");
        
        if (!f_re || !f_im) begin
            `uvm_fatal("SEQ_RUN", "Failed to open fft_in_real.txt or fft_in_imag.txt");
        end

        // Read samples from files and send to driver
        while (!$feof(f_re) && !$feof(f_im)) begin
            status = $fscanf(f_re, "%h\n", val_re);
            if (status != 1) break;
            
            status = $fscanf(f_im, "%h\n", val_im);
            if (status != 1) break;

            tx = my_uvm_transaction::type_id::create(.name("tx"), .contxt(get_full_name()));
            start_item(tx);
            tx.re = val_re;
            tx.im = val_im;
            finish_item(tx);
        end

        `uvm_info("SEQ_RUN", "Finished sending FFT samples.", UVM_LOW);
        $fclose(f_re);
        $fclose(f_im);
    endtask: body
endclass: my_uvm_sequence

typedef uvm_sequencer#(my_uvm_transaction) my_uvm_sequencer;
