// UDP packet parser.
//  - Input: Ethernet frames entering as byte stream (PCAP headers removed),
//           each packet marked with SOF/EOF
//  - Output: UDP datagrams that pass verification (payload portion only),
//            also marked with SOF/EOF
//
// Interface style references existing modules like grayscale/sobel:
// in_* reads data from input FIFO, out_* writes to output FIFO.
//`define OLD_VERSION
`ifdef OLD_VERSION
module udp_parser #(
    parameter DATA_WIDTH = 8
) (
    input  logic                   clock,
    input  logic                   reset,

    // input FIFO (from fifo_ctrl read port）
    output logic                   in_rd_en,
    input  logic                   in_empty,
    input  logic                   in_rd_sof,
    input  logic                   in_rd_eof,
    input  logic [DATA_WIDTH-1:0]  in_dout,

    // output FIFO（from fifo_ctrl write port）
    output logic                   out_wr_en,
    output logic                   out_wr_sof,
    output logic                   out_wr_eof,
    output logic [DATA_WIDTH-1:0]  out_din,
    input  logic                   out_full
);

    ////////////////////////////////////////////////////////////////////////////////
    // Internal constants corresponding to macros in C code
    ////////////////////////////////////////////////////////////////////////////////
    localparam ETH_DST_ADDR_BYTES = 6;
    localparam ETH_SRC_ADDR_BYTES = 6;
    localparam ETH_PROTOCOL_BYTES = 2;

    localparam IP_VERSION_BYTES   = 1;
    localparam IP_HEADER_BYTES    = 1;
    localparam IP_TYPE_BYTES      = 1;
    localparam IP_LENGTH_BYTES    = 2;
    localparam IP_ID_BYTES        = 2;
    localparam IP_FLAG_BYTES      = 2;
    localparam IP_TIME_BYTES      = 1;
    localparam IP_PROTOCOL_BYTES  = 1;
    localparam IP_CHECKSUM_BYTES  = 2;
    localparam IP_SRC_ADDR_BYTES  = 4;
    localparam IP_DST_ADDR_BYTES  = 4;

    localparam UDP_DST_PORT_BYTES = 2;
    localparam UDP_SRC_PORT_BYTES = 2;
    localparam UDP_LENGTH_BYTES   = 2;
    localparam UDP_CHECKSUM_BYTES = 2;

    localparam IP_PROTOCOL_DEF        = 16'h0800;
    localparam IP_VERSION_DEF         = 4'h4;
    localparam UDP_PROTOCOL_DEF       = 8'h11;

    // UDP length includes: UDP header (8B) + payload
    localparam UDP_HEADER_BYTES =   UDP_SRC_PORT_BYTES + UDP_DST_PORT_BYTES +
                                    UDP_LENGTH_BYTES + UDP_CHECKSUM_BYTES;

    ////////////////////////////////////////////////////////////////////////////////
    // State machine definition
    ////////////////////////////////////////////////////////////////////////////////
    typedef enum logic [2:0] {
        S_WAIT_SOF,
        S_ETH,
        S_IP_HDR,
        S_UDP_HDR,
        S_PAYLOAD,
        S_CHECK,
        S_STREAM_OUT
    } state_type;

    state_type state, next_state;

    // General byte counter
    logic [7:0] byte_cnt, byte_cnt_c;


    // Ethernet protocol field
    logic [15:0] eth_protocol, eth_protocol_c;
    // IP-related fields
    logic [3:0]  ip_version_reg, ip_version_reg_c;
    logic [15:0] ip_length, ip_length_c;
    logic [7:0]  ip_protocol, ip_protocol_c;
    logic [31:0] ip_src_addr, ip_src_addr_c;
    logic [31:0] ip_dst_addr, ip_dst_addr_c;
    // UDP-related fields
    logic [15:0] udp_src_port, udp_src_port_c;
    logic [15:0] udp_dst_port, udp_dst_port_c;
    logic [15:0] udp_length,  udp_length_c;
    logic [15:0] udp_checksum, udp_checksum_c;
    // UDP data length (payload only)
    logic [15:0] udp_data_length, udp_data_length_c;
    logic        is_odd_c;
    logic [15:0] udp_data_cnt,    udp_data_cnt_c;
    logic [15:0] udp_data,    udp_data_c;
    // Checksum calculation
    logic [31:0] sum, sum_c;
    logic        checksum_ok, checksum_ok_c;
    // // internal assert signal
    // logic        not_match, not_match_c;

    // Temporary FIFO for buffering datagram until checksum verification passes
    logic        tmp_full, tmp_empty;
    logic [7:0]  tmp_dout;
    logic        tmp_wr_en, tmp_rd_en;
    logic        tmp_rst;

    fifo #(
        .FIFO_DATA_WIDTH (8),
        .FIFO_BUFFER_SIZE(1024)
    ) u_tmp_fifo (
        .reset  (tmp_rst|reset),
        .wr_clk (clock),
        .wr_en  (tmp_wr_en),
        .din    (in_dout),
        .full   (tmp_full),
        .rd_clk (clock),
        .rd_en  (tmp_rd_en),
        .dout   (tmp_dout),
        .empty  (tmp_empty)
    );

    ////////////////////////////////////////////////////////////////////////////////
    // Sequential logic
    ////////////////////////////////////////////////////////////////////////////////
    always_ff @(posedge clock or posedge reset) begin
        if (reset) begin
            state           <= S_WAIT_SOF;
            byte_cnt        <= '0;
            eth_protocol    <= '0;
            ip_version_reg  <= '0;
            ip_length       <= '0;
            ip_protocol     <= '0;
            ip_src_addr     <= '0;
            ip_dst_addr     <= '0;
            udp_src_port    <= '0;
            udp_dst_port    <= '0;
            udp_length      <= '0;
            udp_checksum    <= '0;
            udp_data_length <= '0;
            udp_data_cnt    <= '0;
            sum             <= '0;
            checksum_ok     <= 1'b0;
            udp_data        <= '0;
        end
        else begin
            state           <= next_state;
            byte_cnt        <= byte_cnt_c;
            eth_protocol    <= eth_protocol_c;
            ip_version_reg  <= ip_version_reg_c;
            ip_length       <= ip_length_c;
            ip_protocol     <= ip_protocol_c;
            ip_src_addr     <= ip_src_addr_c;
            ip_dst_addr     <= ip_dst_addr_c;
            udp_src_port    <= udp_src_port_c;
            udp_dst_port    <= udp_dst_port_c;
            udp_length      <= udp_length_c;
            udp_checksum    <= udp_checksum_c;
            udp_data_length <= udp_data_length_c;
            udp_data_cnt    <= udp_data_cnt_c;
            sum             <= sum_c;
            checksum_ok     <= checksum_ok_c;
            udp_data        <= udp_data_c;
        end
    end

    always_comb begin
        // Default: maintain current state
        next_state        = state;
        byte_cnt_c        = byte_cnt;
        eth_protocol_c    = eth_protocol;
        ip_version_reg_c  = ip_version_reg;
        ip_length_c       = ip_length;
        ip_protocol_c     = ip_protocol;
        ip_src_addr_c     = ip_src_addr;
        ip_dst_addr_c     = ip_dst_addr;
        udp_src_port_c    = udp_src_port;
        udp_dst_port_c    = udp_dst_port;
        udp_length_c      = udp_length;
        udp_checksum_c    = udp_checksum;
        udp_data_length_c = udp_data_length;
        udp_data_cnt_c    = udp_data_cnt;
        sum_c             = sum;
        checksum_ok_c     = checksum_ok;
        udp_data_c        = udp_data;
        // Default: no read/write operations
        tmp_rst    = 1'b0;
        in_rd_en   = 1'b0;
        tmp_wr_en  = 1'b0;
        tmp_rd_en  = 1'b0;
        out_wr_en  = 1'b0;
        out_wr_sof = 1'b0;
        out_wr_eof = 1'b0;
        out_din    = '0;        
        case (state)
            S_WAIT_SOF: begin
                if (!in_empty) begin
                    in_rd_en = 1'b1;
                    sum_c = '0;
                    if (in_rd_sof) begin
                        next_state = S_ETH;
                        byte_cnt_c = 8'd1; 
                    end
                end
            end 

            S_ETH: begin
                if (!in_empty) begin
                    in_rd_en = 1'b1;
                    byte_cnt_c = byte_cnt + 1'b1;
                    
                    if (byte_cnt >= 12) begin
                        eth_protocol_c = {eth_protocol[7:0], in_dout};
                    end

                    if (byte_cnt == 13) begin
                        if (eth_protocol_c != IP_PROTOCOL_DEF) begin
                            next_state = S_WAIT_SOF;
                            $display("Error: Not IPv4");
                        end else begin
                            next_state = S_IP_HDR;
                        end
                        byte_cnt_c = '0;
                    end
                end
            end

            S_IP_HDR: begin
                if (!in_empty) begin
                    in_rd_en = 1'b1;
                    byte_cnt_c = byte_cnt + 1'b1;
                    
                    case (byte_cnt)
                        0: begin
                            ip_version_reg_c = in_dout[7:4];
                            if (in_dout[7:4] != 4'h4) begin 
                                next_state = S_WAIT_SOF; 
                                $display("IP version in IP part doesn't match 0x4");
                            end  
                        end
                        2, 3: ip_length_c  = {ip_length[7:0], in_dout};
                        9: begin
                            ip_protocol_c = in_dout;
                            sum_c = sum + ip_protocol_c;
                            if (in_dout != 8'h11) begin
                                next_state = S_WAIT_SOF; 
                                $display("UDP protocol doesn't match 0x11");
                            end
                        end
                        12, 13, 14: ip_src_addr_c = {ip_src_addr[23:0], in_dout};
                        15: begin
                            ip_src_addr_c = {ip_src_addr[23:0], in_dout};
                            sum_c = sum + ip_src_addr_c[31:16] + ip_src_addr_c[15:0];
                        end
                        16, 17, 18: ip_dst_addr_c = {ip_dst_addr[23:0], in_dout};
                        19: begin
                            ip_dst_addr_c = {ip_dst_addr[23:0], in_dout};
                            sum_c = sum + ip_dst_addr_c[31:16] + ip_dst_addr_c[15:0];
                        end
                    endcase

                    if (byte_cnt == 19) begin
                        next_state = S_UDP_HDR;
                        byte_cnt_c = '0;
                    end
                end
            end

            S_UDP_HDR: begin
                if (!in_empty) begin
                    in_rd_en = 1'b1;
                    byte_cnt_c = byte_cnt + 1'b1;

                    case (byte_cnt)
                        0: udp_src_port_c = {udp_src_port[7:0], in_dout};
                        1: begin 
                            udp_src_port_c = {udp_src_port[7:0], in_dout};
                            sum_c = sum + udp_src_port_c;
                        end
                        2: udp_dst_port_c = {udp_dst_port[7:0], in_dout};
                        3: begin
                            udp_dst_port_c = {udp_dst_port[7:0], in_dout};
                            sum_c = sum + udp_dst_port_c;
                        end
                        4: udp_length_c   = {udp_length[7:0], in_dout};
                        5: begin
                            udp_length_c   = {udp_length[7:0], in_dout};
                            sum_c = sum + {udp_length_c,1'b0};
                        end
                        6, 7: udp_checksum_c = {udp_checksum[7:0], in_dout};
                    endcase

                    if (byte_cnt == 7) begin
                        udp_data_length_c = udp_length - 8;
                        next_state = S_PAYLOAD;
                        byte_cnt_c = '0;
                    end
                end
            end
            S_PAYLOAD: begin
                if (!in_empty) begin
                    in_rd_en = 1'b1;
                    tmp_wr_en = 1'b1;
                    udp_data_cnt_c = udp_data_cnt + 1'b1;

                    if (udp_data_cnt == (udp_data_length-1)) begin
                        if ( is_odd_c) begin
                            udp_data_c = {in_dout,8'd0};
                        end else begin
                            udp_data_c = {udp_data[7:0],in_dout};
                        end
                        sum_c = sum + udp_data_c;
                        udp_data_cnt_c = '0;
                        next_state = S_CHECK;
                    end else begin
                        udp_data_c = {udp_data[7:0],in_dout};
                        if(udp_data_cnt[0])begin        //the udp_data_c is ready
                            sum_c = sum + udp_data_c;
                        end
                    end
                end
            end
            S_CHECK: begin
                in_rd_en = 1'b0;
                checksum_ok_c = 1'b0;
                if(sum[31:16]!=16'b0) begin
                    sum_c = sum[15:0] + sum[31:16];
                end else begin
                    sum_c = ~sum;
                    checksum_ok_c = (sum_c[15:0] == udp_checksum)? 1'b1 : 1'b0;
                    if (checksum_ok_c) begin
                        next_state = S_STREAM_OUT;
                    end else begin                      //drop this package
                        $display("The CHECK result doesn't match chechsum");
                        tmp_rst = 1'b1;
                        next_state = S_WAIT_SOF;
                    end
                end
            end
            S_STREAM_OUT: begin
                if(!tmp_empty&&!out_full)begin
                    udp_data_cnt_c = udp_data_cnt + 1'b1;
                    out_wr_en = 1'b1;
                    out_din = tmp_dout;
                    tmp_rd_en = 1'b1;

                    if (udp_data_cnt == 0) begin
                        out_wr_sof = 1'b1;
                    end
                    if (udp_data_cnt == (udp_data_length-1)) begin  //finish
                        out_wr_eof = 1'b1;
                        checksum_ok_c = 1'b0;
                        udp_data_cnt_c = '0;
                        next_state = S_WAIT_SOF;
                    end
                end 
            end
            default: ;
        endcase
    end
    assign is_odd_c = udp_data_length[0];
endmodule



`else
module udp_parser #(
    parameter DATA_WIDTH = 8
) (
    input  logic                   clock,
    input  logic                   reset,

    // input FIFO (from fifo_ctrl read port）
    output logic                   in_rd_en,
    input  logic                   in_empty,
    input  logic                   in_rd_sof,
    input  logic                   in_rd_eof,
    input  logic [DATA_WIDTH-1:0]  in_dout,

    // output FIFO（from fifo_ctrl write port）
    output logic                   out_wr_en,
    output logic                   out_wr_sof,
    output logic                   out_wr_eof,
    output logic [DATA_WIDTH-1:0]  out_din,
    input  logic                   out_full
);

    ////////////////////////////////////////////////////////////////////////////////
    // Internal constants corresponding to macros in C code
    ////////////////////////////////////////////////////////////////////////////////
    localparam ETH_DST_ADDR_BYTES = 6;
    localparam ETH_SRC_ADDR_BYTES = 6;
    localparam ETH_PROTOCOL_BYTES = 2;

    localparam IP_VERSION_BYTES   = 1;
    localparam IP_HEADER_BYTES    = 1;
    localparam IP_TYPE_BYTES      = 1;
    localparam IP_LENGTH_BYTES    = 2;
    localparam IP_ID_BYTES        = 2;
    localparam IP_FLAG_BYTES      = 2;
    localparam IP_TIME_BYTES      = 1;
    localparam IP_PROTOCOL_BYTES  = 1;
    localparam IP_CHECKSUM_BYTES  = 2;
    localparam IP_SRC_ADDR_BYTES  = 4;
    localparam IP_DST_ADDR_BYTES  = 4;

    localparam UDP_DST_PORT_BYTES = 2;
    localparam UDP_SRC_PORT_BYTES = 2;
    localparam UDP_LENGTH_BYTES   = 2;
    localparam UDP_CHECKSUM_BYTES = 2;

    localparam IP_PROTOCOL_DEF        = 16'h0800;
    localparam IP_VERSION_DEF         = 4'h4;
    localparam UDP_PROTOCOL_DEF       = 8'h11;

    // UDP length includes: UDP header (8B) + payload
    localparam UDP_HEADER_BYTES =   UDP_SRC_PORT_BYTES + UDP_DST_PORT_BYTES +
                                    UDP_LENGTH_BYTES + UDP_CHECKSUM_BYTES;

    ////////////////////////////////////////////////////////////////////////////////
    // State machine definition
    ////////////////////////////////////////////////////////////////////////////////
    typedef enum logic [2:0] {
        S_WAIT_SOF,
        S_ETH,
        S_IP_HDR,
        S_UDP_HDR,
        S_PAYLOAD,
        S_CHECK,
        S_STREAM_OUT
    } state_type;

    state_type state, next_state;

    // General byte counter
    logic [7:0] byte_cnt, byte_cnt_c;


    // Ethernet protocol field
    logic [15:0] eth_protocol, eth_protocol_c;
    // IP-related fields
    logic [3:0]  ip_version_reg, ip_version_reg_c;
    logic [15:0] ip_length, ip_length_c;
    logic [7:0]  ip_protocol, ip_protocol_c;
    logic [31:0] ip_src_addr, ip_src_addr_c;
    logic [31:0] ip_dst_addr, ip_dst_addr_c;
    // UDP-related fields
    logic [15:0] udp_src_port, udp_src_port_c;
    logic [15:0] udp_dst_port, udp_dst_port_c;
    logic [15:0] udp_length,  udp_length_c;
    logic [15:0] udp_checksum, udp_checksum_c;
    // UDP data length (payload only)
    logic [15:0] udp_data_length, udp_data_length_c;
    logic        is_odd_c;
    logic [15:0] udp_data_cnt,    udp_data_cnt_c;
    logic [15:0] udp_data,    udp_data_c;
    // Checksum calculation
    logic [31:0] sum, sum_c;
    logic        checksum_ok, checksum_ok_c;
    // // internal assert signal
    // logic        not_match, not_match_c;

    // Temporary FIFO for buffering datagram until checksum verification passes
    logic        tmp_full, tmp_empty;
    logic [7:0]  tmp_dout;
    logic        tmp_wr_en, tmp_rd_en;
    logic        tmp_rst;

    fifo #(
        .FIFO_DATA_WIDTH (8),
        .FIFO_BUFFER_SIZE(1024)
    ) u_tmp_fifo (
        .reset  (tmp_rst|reset),
        .wr_clk (clock),
        .wr_en  (tmp_wr_en),
        .din    (in_dout),
        .full   (tmp_full),
        .rd_clk (clock),
        .rd_en  (tmp_rd_en),
        .dout   (tmp_dout),
        .empty  (tmp_empty)
    );

    ////////////////////////////////////////////////////////////////////////////////
    // Sequential logic
    ////////////////////////////////////////////////////////////////////////////////
    always_ff @(posedge clock or posedge reset) begin
        if (reset) begin
            state           <= S_WAIT_SOF;
            byte_cnt        <= '0;
            eth_protocol    <= '0;
            ip_version_reg  <= '0;
            ip_length       <= '0;
            ip_protocol     <= '0;
            ip_src_addr     <= '0;
            ip_dst_addr     <= '0;
            udp_src_port    <= '0;
            udp_dst_port    <= '0;
            udp_length      <= '0;
            udp_checksum    <= '0;
            udp_data_length <= '0;
            udp_data_cnt    <= '0;
            sum             <= '0;
            checksum_ok     <= 1'b0;
            udp_data        <= '0;
        end
        else begin
            state           <= next_state;
            byte_cnt        <= byte_cnt_c;
            eth_protocol    <= eth_protocol_c;
            ip_version_reg  <= ip_version_reg_c;
            ip_length       <= ip_length_c;
            ip_protocol     <= ip_protocol_c;
            ip_src_addr     <= ip_src_addr_c;
            ip_dst_addr     <= ip_dst_addr_c;
            udp_src_port    <= udp_src_port_c;
            udp_dst_port    <= udp_dst_port_c;
            udp_length      <= udp_length_c;
            udp_checksum    <= udp_checksum_c;
            udp_data_length <= udp_data_length_c;
            udp_data_cnt    <= udp_data_cnt_c;
            sum             <= sum_c;
            checksum_ok     <= checksum_ok_c;
            udp_data        <= udp_data_c;
        end
    end

    always_comb begin
        // Default: maintain current state
        next_state        = state;
        byte_cnt_c        = byte_cnt;
        eth_protocol_c    = eth_protocol;
        ip_version_reg_c  = ip_version_reg;
        ip_length_c       = ip_length;
        ip_protocol_c     = ip_protocol;
        ip_src_addr_c     = ip_src_addr;
        ip_dst_addr_c     = ip_dst_addr;
        udp_src_port_c    = udp_src_port;
        udp_dst_port_c    = udp_dst_port;
        udp_length_c      = udp_length;
        udp_checksum_c    = udp_checksum;
        udp_data_length_c = udp_data_length;
        udp_data_cnt_c    = udp_data_cnt;
        sum_c             = sum;
        checksum_ok_c     = checksum_ok;
        udp_data_c        = udp_data;
        // Default: no read/write operations
        tmp_rst    = 1'b0;
        in_rd_en   = 1'b0;
        tmp_wr_en  = 1'b0;
        tmp_rd_en  = 1'b0;
        out_wr_en  = 1'b0;
        out_wr_sof = 1'b0;
        out_wr_eof = 1'b0;
        out_din    = '0;        
        case (state)
            S_WAIT_SOF: begin
                if (!in_empty) begin
                    in_rd_en = 1'b1;
                    sum_c = '0;
                    if (in_rd_sof) begin
                        next_state = S_ETH;
                        byte_cnt_c = 8'd1; 
                    end
                end
            end 

            S_ETH: begin
                if (!in_empty) begin
                    in_rd_en = 1'b1;
                    byte_cnt_c = byte_cnt + 1'b1;
                    
                    if (byte_cnt >= 12) begin
                        eth_protocol_c = {eth_protocol[7:0], in_dout};
                    end

                    if (byte_cnt == 13) begin
                        if (eth_protocol_c != IP_PROTOCOL_DEF) begin
                            next_state = S_WAIT_SOF;
                            $display("Error: Not IPv4");
                        end else begin
                            next_state = S_IP_HDR;
                        end
                        byte_cnt_c = '0;
                    end
                end
            end

            S_IP_HDR: begin
                if (!in_empty) begin
                    in_rd_en = 1'b1;
                    byte_cnt_c = byte_cnt + 1'b1;
                    
                    case (byte_cnt)
                        0: begin
                            ip_version_reg_c = in_dout[7:4];
                            if (in_dout[7:4] != 4'h4) begin 
                                next_state = S_WAIT_SOF; 
                                $display("IP version in IP part doesn't match 0x4");
                            end  
                        end
                        2, 3: ip_length_c  = {ip_length[7:0], in_dout};
                        9: begin
                            ip_protocol_c = in_dout;
                            sum_c = sum + ip_protocol_c;
                            if (in_dout != 8'h11) begin
                                next_state = S_WAIT_SOF; 
                                $display("UDP protocol doesn't match 0x11");
                            end
                        end
                        12, 13, 14: ip_src_addr_c = {ip_src_addr[23:0], in_dout};
                        15: begin
                            ip_src_addr_c = {ip_src_addr[23:0], in_dout};
                            sum_c = sum + ip_src_addr_c[31:16] + ip_src_addr_c[15:0];
                        end
                        16, 17, 18: ip_dst_addr_c = {ip_dst_addr[23:0], in_dout};
                        19: begin
                            ip_dst_addr_c = {ip_dst_addr[23:0], in_dout};
                            sum_c = sum + ip_dst_addr_c[31:16] + ip_dst_addr_c[15:0];
                        end
                    endcase

                    if (byte_cnt == 19) begin
                        next_state = S_UDP_HDR;
                        byte_cnt_c = '0;
                    end
                end
            end

            S_UDP_HDR: begin
                if (!in_empty) begin
                    in_rd_en = 1'b1;
                    byte_cnt_c = byte_cnt + 1'b1;

                    case (byte_cnt)
                        0: udp_src_port_c = {udp_src_port[7:0], in_dout};
                        1: begin 
                            udp_src_port_c = {udp_src_port[7:0], in_dout};
                            sum_c = sum + udp_src_port_c;
                        end
                        2: udp_dst_port_c = {udp_dst_port[7:0], in_dout};
                        3: begin
                            udp_dst_port_c = {udp_dst_port[7:0], in_dout};
                            sum_c = sum + udp_dst_port_c;
                        end
                        4: udp_length_c   = {udp_length[7:0], in_dout};
                        5: begin
                            udp_length_c   = {udp_length[7:0], in_dout};
                            sum_c = sum + {udp_length_c,1'b0};
                        end
                        6, 7: udp_checksum_c = {udp_checksum[7:0], in_dout};
                    endcase

                    if (byte_cnt == 7) begin
                        udp_data_length_c = udp_length - 9;
                        next_state = S_PAYLOAD;
                        byte_cnt_c = '0;
                    end
                end
            end
            S_PAYLOAD: begin
                if (!in_empty) begin
                    in_rd_en = 1'b1;
                    tmp_wr_en = 1'b1;
                    udp_data_cnt_c = udp_data_cnt + 1'b1;

                    if (udp_data_cnt == udp_data_length) begin
                        if ( is_odd_c) begin
                            udp_data_c = {in_dout,8'd0};
                        end else begin
                            udp_data_c = {udp_data[7:0],in_dout};
                        end
                        sum_c = sum + udp_data_c;
                        udp_data_cnt_c = '0;
                        next_state = S_CHECK;
                    end else begin
                        udp_data_c = {udp_data[7:0],in_dout};
                        if(udp_data_cnt[0])begin        //the udp_data_c is ready
                            sum_c = sum + udp_data_c;
                        end
                    end
                end
            end
            S_CHECK: begin
                in_rd_en = 1'b0;
                checksum_ok_c = 1'b0;
                if(sum[31:16]!=16'b0) begin
                    sum_c = sum[15:0] + sum[31:16];
                end else begin
                    sum_c = ~sum;
                    checksum_ok_c = (sum_c[15:0] == udp_checksum)? 1'b1 : 1'b0;
                    if (checksum_ok_c) begin
                        next_state = S_STREAM_OUT;
                    end else begin                      //drop this package
                        $display("The CHECK result doesn't match chechsum");
                        tmp_rst = 1'b1;
                        next_state = S_WAIT_SOF;
                    end
                end
            end
            S_STREAM_OUT: begin
                if(!tmp_empty&&!out_full)begin
                    udp_data_cnt_c = udp_data_cnt + 1'b1;
                    out_wr_en = 1'b1;
                    out_din = tmp_dout;
                    tmp_rd_en = 1'b1;

                    if (udp_data_cnt == 0) begin
                        out_wr_sof = 1'b1;
                    end
                    if (udp_data_cnt == udp_data_length) begin  //finish
                        out_wr_eof = 1'b1;
                        checksum_ok_c = 1'b0;
                        udp_data_cnt_c = '0;
                        next_state = S_WAIT_SOF;
                    end
                end 
            end
            default: ;
        endcase
    end
    assign is_odd_c = ~udp_data_length[0];
endmodule


`endif


