import uvm_pkg::*;

class my_uvm_transaction extends uvm_sequence_item;
    logic [31:0] data;

    function new(string name = "");
        super.new(name);
    endfunction: new

    `uvm_object_utils_begin(my_uvm_transaction)
        `uvm_field_int(data, UVM_ALL_ON)
    `uvm_object_utils_end
endclass: my_uvm_transaction


class my_uvm_sequence extends uvm_sequence#(my_uvm_transaction);
    `uvm_object_utils(my_uvm_sequence)

    function new(string name = "");
        super.new(name);
    endfunction: new

    task body();        
        my_uvm_transaction tx;
        int f_in;
        int status;
        logic [31:0] val;

        `uvm_info("SEQ_RUN", "Loading DNN input samples from x_test.txt...", UVM_LOW);

        // Path relative to where the simulation runs (usually sim/ directory)
        f_in = $fopen("../source/x_test.txt", "r");
        
        if (!f_in) begin
            `uvm_fatal("SEQ_RUN", "Failed to open x_test.txt");
        end

        // Read samples from file and send to driver
        while (!$feof(f_in)) begin
            status = $fscanf(f_in, "%h\n", val);
            if (status != 1) break;

            tx = my_uvm_transaction::type_id::create(.name("tx"), .contxt(get_full_name()));
            start_item(tx);
            tx.data = val;
            finish_item(tx);
        end

        `uvm_info("SEQ_RUN", "Finished sending DNN samples.", UVM_LOW);
        $fclose(f_in);
    endtask: body
endclass: my_uvm_sequence

typedef uvm_sequencer#(my_uvm_transaction) my_uvm_sequencer;
