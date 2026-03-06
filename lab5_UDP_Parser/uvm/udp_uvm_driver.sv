import uvm_pkg::*;


// Driver reads PCAP file and streams only packet bytes into DUT.
class udp_uvm_driver extends uvm_component;
    `uvm_component_utils(udp_uvm_driver)

    virtual udp_uvm_if vif;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        void'(uvm_config_db#(virtual udp_uvm_if)::get(this, "", "vif", vif));
    endfunction

    virtual task run_phase(uvm_phase phase);
        int in_file;
        int n;
        int packet_size;
        int j;
        int unsigned cycle_cnt;
        byte unsigned file_header   [0:PCAP_FILE_HEADER_SIZE-1];
        byte unsigned packet_header [0:PCAP_PACKET_HEADER_SIZE-1];
        byte unsigned b;

        // extend sim a bit after we finish driving


        phase.raise_objection(this);
        cycle_cnt = 0;
        // wait for reset
        @(posedge vif.reset);
        @(negedge vif.reset);

        vif.in_wr_en  <= 1'b0;
        vif.in_wr_sof <= 1'b0;
        vif.in_wr_eof <= 1'b0;
        vif.in_din    <= 8'h00;

        in_file = $fopen(PCAP_IN_NAME, "rb");
        if (!in_file) begin
            `uvm_fatal("UDP_DRV", $sformatf("Failed to open PCAP file %s", PCAP_IN_NAME))
        end

        // skip global header
        n = $fread(file_header, in_file);
        if (n != PCAP_FILE_HEADER_SIZE) begin
            `uvm_fatal("UDP_DRV", "Failed to read PCAP global header")
        end

        // loop packets
        while (!$feof(in_file)) begin
            // read per-packet header
            packet_header = '{default:8'h00};
            n = $fread(packet_header, in_file);
            if (n != PCAP_PACKET_HEADER_SIZE) break;

            // incl_len is bytes 8..11, little endian in typical PCAP; in lecture example they used {<<8{[8:11]}}
            // We'll interpret as little-endian uint32.
            packet_size = (packet_header[8]) |
                          (packet_header[9]  << 8) |
                          (packet_header[10] << 16) |
                          (packet_header[11] << 24);

            j = 0;
            while (j < packet_size) begin
                @(negedge vif.clock);
                if (!vif.in_full) begin
                    // read one byte
                    n = $fread(b, in_file);
                    if (n != 1) begin
                        j = packet_size; // exit packet
                    end
                    else begin
                        vif.in_din    <= b;
                        vif.in_wr_en  <= 1'b1;
                        vif.in_wr_sof <= (j == 0);
                        vif.in_wr_eof <= (j == packet_size-1);
                        j++;
                    end
                end
                else begin
                    vif.in_wr_en  <= 1'b0;
                    vif.in_wr_sof <= 1'b0;
                    vif.in_wr_eof <= 1'b0;
                end
                cycle_cnt++;
            end

            // deassert between packets
            @(negedge vif.clock);
            vif.in_wr_en  <= 1'b0;
            vif.in_wr_sof <= 1'b0;
            vif.in_wr_eof <= 1'b0;
            cycle_cnt++;
        end

        $fclose(in_file);
        `uvm_info("UDP_DRV", "Finished streaming PCAP packets.", UVM_LOW)

        // Wait for the last packet to be processed (indicated by out_rd_eof)
        while(!vif.out_rd_eof) begin
            @(posedge vif.clock);
            cycle_cnt++;
        end
        @(posedge vif.clock);

        $fclose(in_file);
        `uvm_info("UDP_DRV", $sformatf("\nTotal cycles: %d\n", cycle_cnt-5), UVM_LOW)

        phase.drop_objection(this);
    endtask
endclass

