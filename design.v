// 1-bit D Flip-Flop with asynchronous active-low reset
// Author: Ansh Pandey (AnshInTech)
// B.Tech ECE, NEHU, 2024-2028
//
// On every rising edge of clk, q follows d.
// rst_n = 0 clears q to 0 immediately, without waiting for clk.
// rst_n = 1 enables normal operation.
//
// Truth table (at posedge clk, rst_n = 1):
//   d = 0  ->  q = 0
//   d = 1  ->  q = 1
// If d changes between clock edges, q does not change until
// the next rising edge.

module d_flip_flop (
    input  wire clk,    // clock
    input  wire rst_n,  // asynchronous reset, active low
    input  wire d,      // data input
    output reg  q       // data output
);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            q <= 1'b0;
        else
            q <= d;
    end

endmodule
