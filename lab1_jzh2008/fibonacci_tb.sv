`timescale 1ns/1ns

module fibonacci_tb;

    logic clk;
    logic reset = 1'b0;
    logic [15:0] din = 16'h0;
    logic start = 1'b0;
    logic [15:0] dout;
    logic done;

    // instantiate your design
    fibonacci fib(clk, reset, din, start, dout, done);

    // Clock Generator
    always begin
        clk = 1'b0;
        #5;
        clk = 1'b1;
        #5;
    end

    initial begin
        $dumpfile("fib.vcd");
        $dumpvars( );

        // Reset
        #0 reset = 0;
        #10 reset = 1;
        #10 reset = 0;

        /* ------------- Input of 5 ------------- */
        // Inputs into module/ Assert start
        #10;
        din = 16'd5;
        start = 1'b1;
        #10 start = 1'b0;

        // Wait until calculation is done
        #10 wait (done == 1'b1);

        // Display Result
        $display("-----------------------------------------");
        $display("Input: %d", din);
        if (dout === 5)
            $display("CORRECT RESULT: %d, GOOD JOB!", dout);
        else
            $display("INCORRECT RESULT: %d, SHOULD BE: 5", dout);


        /* ----------------------
           TEST MORE INPUTS HERE
           ---------------------
        */
        exc(16'd0, 20);
        exc(16'd1, 10);
        exc(16'd8, 20);
        exc(16'd11, 20);
        exc(16'd12, 20);
        exc(16'd24, 20); //max

        // Done
        #40;
        $stop;
    end

    task automatic exc(input logic [15:0] var_x, input int delay_time);
        #(delay_time);
        din = var_x;
        start = 1'b1;
        #10 start = 1'b0;

        // Wait until calculation is done
        #10 wait (done == 1'b1);

        // Display Result
        $display("-----------------------------------------");
        $display("Input: %d", din);
        if (dout === gold_ref(din))
            $display("CORRECT RESULT: %d, GOOD JOB!", dout);
        else
            $display("INCORRECT RESULT: %d, SHOULD BE: %d", dout, gold_ref(din));
    endtask

    function automatic logic [15:0] gold_ref (input logic [15:0] var_x);
        logic [15:0] t;
        begin
            if(var_x==0) begin
                t = 16'b0;
            end
            else if(var_x==1) begin
                t = 16'b1;
            end
            else begin
                t = gold_ref(var_x-1) + gold_ref(var_x-2);
            end
            return t;
        end
    endfunction
endmodule
