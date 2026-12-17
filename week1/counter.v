`timescale 1ns / 1ps

module counter (
    input  wire       clk,
    input  wire       rst,  // Synchronous active-high reset
    input  wire       ce,   // Clock enable (1 = increment, 0 = hold)
    output reg  [3:0] q
);

    always @(posedge clk) begin
        if (rst) begin
            q <= 4'h0;
        end else if (ce) begin
            q <= q + 4'd1;
        end
    end

endmodule
