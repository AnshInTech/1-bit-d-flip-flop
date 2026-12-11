// Testbench for the 1-bit D Flip-Flop
// Simulates with: iverilog -o testbench.vvp design.v testbench.v
//                 vvp testbench.vvp
// Waveform: open dumpfile.vcd in GTKWave

`timescale 1ns/1ns

module tb;
    reg  clk;
    reg  rst_n;
    reg  d;
    wire q;

    integer errors;

    // DUT: D flip-flop under test
    d_flip_flop dut (
        .clk   (clk),
        .rst_n (rst_n),
        .d     (d),
        .q     (q)
    );

    // Clock: 10 ns period (100 MHz)
    initial clk = 1'b0;
    always #5 clk = ~clk;

    // Check q after a clock edge, after it has settled
    task check;
        input expected;
        input [8*32-1:0] name;
        begin
            #1;
            if (q !== expected) begin
                $display("FAIL: %0s at %0t ns: d=%b, q=%b, expected=%b",
                         name, $time, d, q, expected);
                errors = errors + 1;
            end else begin
                $display("PASS: %0s at %0t ns: d=%b, q=%b",
                         name, $time, d, q);
            end
        end
    endtask

    initial begin
        errors = 0;
        rst_n = 1'b0;
        d     = 1'b0;

        // 1. Reset: q must be 0 while rst_n = 0, even without a clock edge
        #12;
        if (q !== 1'b0) begin
            $display("FAIL: reset did not clear q, q=%b", q);
            errors = errors + 1;
        end else begin
            $display("PASS: async reset clears q to 0");
        end

        // Release reset between clock edges
        @(negedge clk);
        rst_n = 1'b1;

        // 2. d = 1 -> q = 1 on the next rising edge
        d = 1'b1;
        @(posedge clk); check(1'b1, "d=1 captured");

        // 3. d = 0 -> q = 0 on the next rising edge
        d = 1'b0;
        @(posedge clk); check(1'b0, "d=0 captured");

        // 4. d changes between edges: q must NOT change until the next edge
        @(negedge clk);
        d = 1'b1;
        #1;
        if (q !== 1'b0) begin
            $display("FAIL: q changed between clock edges, q=%b", q);
            errors = errors + 1;
        end else begin
            $display("PASS: q holds between clock edges");
        end
        @(posedge clk); check(1'b1, "d=1 captured after hold");

        // 5. Hold d = 1 for two clock cycles: q stays 1
        @(posedge clk); check(1'b1, "d=1 held");

        // 6. Async reset in the middle of a cycle: q must go to 0 at once
        @(negedge clk);
        rst_n = 1'b0;
        #1;
        if (q !== 1'b0) begin
            $display("FAIL: async reset mid-cycle did not clear q, q=%b", q);
            errors = errors + 1;
        end else begin
            $display("PASS: async reset clears q mid-cycle");
        end

        // Release reset, then capture d = 1 again
        @(negedge clk);
        rst_n = 1'b1;
        d = 1'b1;
        @(posedge clk); check(1'b1, "d=1 captured after reset");

        // 7. Final check: d = 0
        d = 1'b0;
        @(posedge clk); check(1'b0, "d=0 captured at end");

        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("TESTS FAILED: %0d error(s)", errors);

        $finish;
    end

    initial begin
        $dumpfile("dumpfile.vcd");
        $dumpvars(0, tb);
    end
endmodule
