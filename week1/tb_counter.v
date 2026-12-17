`timescale 1ns / 1ps

module tb_counter;

    reg        clk;
    reg        rst;
    reg        ce;
    wire [3:0] q;

    integer errors;
    integer i;
    reg [3:0] expected;

    counter dut (
        .clk (clk),
        .rst (rst),
        .ce  (ce),
        .q   (q)
    );

    // 100 MHz clock (10 ns period)
    initial clk = 1'b0;
    always #5 clk = ~clk;

    task check_q;
        input [3:0] exp;
        input [255:0] msg;
        begin
            #1; // Allow NBA update to settle after posedge clk
            if (q !== exp) begin
                $display("ERROR [%0t] %0s: expected q=0x%h, got q=0x%h", $time, msg, exp, q);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        $timeformat(-9, 0, " ns", 0);
        $dumpfile("build/counter.vcd");
        $dumpvars(0, tb_counter);

        errors = 0;
        rst    = 1'b1;
        ce     = 1'b0;

        // 1. Verify synchronous reset holds q at 0
        @(posedge clk);
        check_q(4'h0, "sync reset cycle 1");
        @(posedge clk);
        check_q(4'h0, "sync reset cycle 2");

        // 2. Release reset and count 0 -> 5
        @(negedge clk);
        rst = 1'b0;
        ce  = 1'b1;
        expected = 4'h0;
        for (i = 0; i < 5; i = i + 1) begin
            @(posedge clk);
            expected = expected + 4'd1;
            check_q(expected, "counting up");
        end

        // 3. Hold cycles with ce = 0 (q must stay at 4'h5)
        @(negedge clk);
        ce = 1'b0;
        for (i = 0; i < 3; i = i + 1) begin
            @(posedge clk);
            check_q(4'h5, "ce=0 hold cycle");
        end

        // 4. Resume counting through 4'hF -> 4'h0 rollover and beyond
        @(negedge clk);
        ce = 1'b1;
        for (i = 0; i < 13; i = i + 1) begin
            @(posedge clk);
            expected = expected + 4'd1; // Wraps 4'hF -> 4'h0 naturally
            check_q(expected, "count and rollover");
        end

        // 5. Synchronous reset priority over ce = 1
        @(negedge clk);
        rst = 1'b1;
        ce  = 1'b1;
        @(posedge clk);
        check_q(4'h0, "sync reset priority");

        @(negedge clk);
        rst = 1'b0;
        ce  = 1'b0;
        @(posedge clk);
        check_q(4'h0, "post-reset idle");

        if (errors == 0) begin
            $display("PASS: All counter checks passed.");
        end else begin
            $display("FAIL: %0d error(s) detected.", errors);
            $fatal(1, "Testbench failed.");
        end

        $finish;
    end

endmodule
