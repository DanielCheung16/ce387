import uvm_pkg::*;

class cordic_uvm_transaction_in extends uvm_sequence_item;
    `uvm_object_utils(cordic_uvm_transaction_in)

    rand int unsigned data;

    function new(string name="cordic_uvm_transaction_in");
        super.new(name);
    endfunction
endclass

class cordic_uvm_transaction_out extends uvm_sequence_item;
    `uvm_object_utils(cordic_uvm_transaction_out)

    rand shortint unsigned data;

    function new(string name="cordic_uvm_transaction_out");
        super.new(name);
    endfunction
endclass
