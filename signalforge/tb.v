`timescale 1ns/1ps
module tb;
    reg clk, rst, in_valid, out_ready;
    reg signed [7:0] in_data;
    wire in_ready, out_valid;
    wire signed [23:0] out_data;
    signalforge_top dut(.*);
    integer f, n, cycle, expected;
    reg ready, valid;
    initial begin
        clk = 0;
        f = $fopen("trace.txt","r");
        if (!f) $fatal(1,"open trace");
        $dumpfile("stream.vcd");
        $dumpvars(1,tb);
        cycle = 0;
        while (!$feof(f)) begin
            n = $fscanf(f,"%d %d %d %d %d %d %d\n",
                rst,in_valid,in_data,out_ready,ready,valid,expected);
            if (n != 7) $fatal(1,"short row");
            #4;
            if (in_ready !== ready || out_valid !== valid ||
                (valid && out_data !== expected[23:0]))
                $fatal(1,"cycle=%0d ready/valid/data=%b/%b/%d expected=%b/%b/%d",
                    cycle,in_ready,out_valid,out_data,ready,valid,expected);
            #1 clk = 1;
            #5 clk = 0;
            cycle = cycle + 1;
            if (cycle == 180) $dumpoff;
        end
        if (cycle == 0) $fatal(1,"empty trace");
        $display("PASS cycles=%0d",cycle);
        $finish;
    end
endmodule
