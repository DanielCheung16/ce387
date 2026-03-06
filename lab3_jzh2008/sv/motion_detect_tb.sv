
`timescale 1 ns / 1 ns

module motion_detect_tb;

    localparam string IMG_IN_NAME  = "pedestrians.bmp";
    localparam string BASE_IN_NAME  = "base.bmp";
    localparam string IMG_OUT_NAME = "output.bmp";
    localparam string IMG_CMP_NAME = "img_out.bmp";
    localparam CLOCK_PERIOD = 10;

    logic clock = 1'b1;
    logic reset = '0;
    logic start = '0;
    logic done  = '0;

    logic back_wr_en = '0, back_full;
    logic [23:0] back_din = '0;
    logic origin_wr_en, origin_full;
    logic [23:0] origin_din;
    logic final_rd_en, final_empty;
    logic [23:0] final_dout;

    logic   hold_clock    = '0;
    logic   in_write_done = '0;
    logic   out_read_done = '0;
    integer out_errors    = '0;

    localparam WIDTH = 768;
    localparam HEIGHT = 576;
    localparam BMP_HEADER_SIZE = 54;
    localparam BYTES_PER_PIXEL = 3;
    localparam BMP_DATA_SIZE = WIDTH*HEIGHT*BYTES_PER_PIXEL;


    motion_detect_top u_motion_detect_top(
                          .clock        	(clock         ),
                          .reset        	(reset         ),
                          .back_wr_en   	(back_wr_en    ),
                          .back_din     	(back_din      ),
                          .back_full    	(back_full     ),
                          .origin_wr_en 	(origin_wr_en  ),
                          .origin_din   	(origin_din    ),
                          .origin_full  	(origin_full   ),
                          .final_rd_en  	(final_rd_en   ),
                          .final_dout   	(final_dout    ),
                          .final_empty  	(final_empty   )
                      );


    //
    always begin
        clock = 1'b1;
        #(CLOCK_PERIOD/2);
        clock = 1'b0;
        #(CLOCK_PERIOD/2);
    end

    initial begin
        @(posedge clock);
        reset = 1'b1;
        @(posedge clock);
        reset = 1'b0;
    end

    initial begin : tb_process
        longint unsigned start_time, end_time;

        @(negedge reset);
        @(posedge clock);
        start_time = $time;

        // start
        $display("@ %0t: Beginning simulation...", start_time);
        start = 1'b1;
        @(posedge clock);
        start = 1'b0;

        wait(out_read_done);
        end_time = $time;

        // report metrics
        $display("@ %0t: Simulation completed.", end_time);
        $display("Total simulation cycle count: %0d", (end_time-start_time)/CLOCK_PERIOD);
        $display("Total error count: %0d", out_errors);

        // end the simulation
        $finish;
    end

    initial begin : img_read_process
        int i, r, r1;
        int in_file, base_file;
        logic [7:0] bmp_header [0:BMP_HEADER_SIZE-1];
        logic [7:0] bmp_header1 [0:BMP_HEADER_SIZE-1];

        @(negedge reset);
        $display("@ %0t: Loading file %s...\n Loading file %s...", $time, IMG_IN_NAME,BASE_IN_NAME);

        in_file = $fopen(IMG_IN_NAME, "rb");
        base_file = $fopen(BASE_IN_NAME, "rb" );

        if (in_file == 0)
            $fatal(1, "Cannot open %s", IMG_IN_NAME);
        if (base_file == 0)
            $fatal(1, "Cannot open %s", BASE_IN_NAME);

        origin_wr_en = 1'b0;
        back_wr_en = 1'b0;

        // Skip BMP header
        r = $fread(bmp_header, in_file, 0, BMP_HEADER_SIZE);
        r1 = $fread(bmp_header1, base_file, 0, BMP_HEADER_SIZE);

        // Read data from image file
        i = 0;
        while ( i < BMP_DATA_SIZE ) begin
            @(negedge clock);
            origin_wr_en = 1'b0;
            back_wr_en = 1'b0;
            if (!back_full && !origin_full) begin
                r = $fread(origin_din, in_file, BMP_HEADER_SIZE+i, BYTES_PER_PIXEL);
                r1 = $fread(back_din, base_file, BMP_HEADER_SIZE+i, BYTES_PER_PIXEL);
                origin_wr_en = 1'b1;
                back_wr_en = 1'b1;
                i += BYTES_PER_PIXEL;
            end
        end

        @(negedge clock);
        origin_wr_en = 1'b0;
        back_wr_en = 1'b0;
        $fclose(in_file);
        $fclose(base_file);
        in_write_done = 1'b1;
    end

    initial begin : img_write_process
        int i, r;
        int out_file;
        int cmp_file;
        logic [23:0] cmp_dout;
        logic [7:0] bmp_header [0:BMP_HEADER_SIZE-1];

        @(negedge reset);
        @(negedge clock);

        $display("@ %0t: Comparing file %s...", $time, IMG_OUT_NAME);

        out_file = $fopen(IMG_OUT_NAME, "wb");
        cmp_file = $fopen(IMG_CMP_NAME, "rb");
        final_rd_en = 1'b0;

        // Copy the BMP header
        r = $fread(bmp_header, cmp_file, 0, BMP_HEADER_SIZE);
        for (i = 0; i < BMP_HEADER_SIZE; i++) begin
            $fwrite(out_file, "%c", bmp_header[i]);
        end

        i = 0;
        while (i < BMP_DATA_SIZE) begin
            @(negedge clock);
            final_rd_en = 1'b0;
            if (final_empty == 1'b0) begin
                r = $fread(cmp_dout, cmp_file, BMP_HEADER_SIZE+i, BYTES_PER_PIXEL);
                $fwrite(out_file, "%c%c%c", final_dout[23:16], final_dout[15:8], final_dout[7:0]);

                if (cmp_dout != final_dout) begin
                    out_errors += 1;
                    $write("@ %0t: %s(%0d): ERROR: %x != %x at address 0x%x.\n", $time, IMG_OUT_NAME, i+1, final_dout, cmp_dout, i);
                end
                final_rd_en = 1'b1;
                i += BYTES_PER_PIXEL;
            end
        end

        @(negedge clock);
        final_rd_en = 1'b0;
        $fclose(out_file);
        $fclose(cmp_file);
        out_read_done = 1'b1;
    end

endmodule
