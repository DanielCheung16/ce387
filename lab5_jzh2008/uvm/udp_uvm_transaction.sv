import uvm_pkg::*;

class udp_uvm_transaction extends uvm_sequence_item;
    `uvm_object_utils(udp_uvm_transaction)

    rand byte unsigned data;

    function new(string name="udp_uvm_transaction");
        super.new(name);
    endfunction
endclass

