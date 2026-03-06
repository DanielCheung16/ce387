module bram_dual_port
    #(parameter BRAM_ADDR_WIDTH = 10,
      parameter BRAM_DATA_WIDTH = 8)
     (input  logic clock,
      input  logic [BRAM_ADDR_WIDTH-1:0] addr_a,
      input  logic [BRAM_DATA_WIDTH-1:0] din_a,
      input  logic wr_en_a,
      output logic [BRAM_DATA_WIDTH-1:0] dout_a,
      input  logic [BRAM_ADDR_WIDTH-1:0] addr_b,
      input  logic [BRAM_DATA_WIDTH-1:0] din_b,
      input  logic wr_en_b,
      output logic [BRAM_DATA_WIDTH-1:0] dout_b);

    logic [BRAM_DATA_WIDTH-1:0] mem [2**BRAM_ADDR_WIDTH-1:0];

    // port A
    always_ff @(posedge clock) begin
        dout_a <= mem[addr_a];
        if (wr_en_a)
            mem[addr_a] <= din_a;
    end
    // port B
    always_ff @(posedge clock) begin
        dout_b <= mem[addr_b];
        if (wr_en_b)
            mem[addr_b] <= din_b;
    end

endmodule

// logic [BRAM_ADDR_WIDTH-1:0] t_addr_a;
// logic [BRAM_ADDR_WIDTH-1:0] t_addr_b;
// // port A
// assign dout_a = mem[t_addr_a];
// always_ff @(posedge clock) begin
//     t_addr_a <= addr_a;
//     if (wr_en_a)
//         mem[addr_a] <= din_a;
// end
// // port B
// assign dout_b = mem[t_addr_b];
// always_ff @(posedge clock) begin
//     t_addr_b <= addr_b;
//     if (wr_en_b)
//         mem[addr_b] <= din_b;
// end
