`ifndef __UDP_GLOBALS__
`define __UDP_GLOBALS__

    // basic timing
    localparam int CLOCK_PERIOD = 10;

    // pcap headers
    localparam int PCAP_FILE_HEADER_SIZE   = 24;
    localparam int PCAP_PACKET_HEADER_SIZE = 16;

    // files (resolved relative to uvm/sim working directory)
    localparam string PCAP_IN_NAME   = "test.pcap";
    localparam string GOLDEN_OUT_NAME = "test_output.txt";
    // optional: save DUT output stream for debugging
    localparam string DUT_OUT_NAME = "dut_output.txt";

`endif

