// Compare the parallel direct specialization to handwritten.v, depth one.
// Inputs may even change under backpressure. Only accepted data matters.
module miter(input clk, rst, in_valid, out_ready, input [7:0] in_data,
             output mismatch);
    wire ready_a, ready_b, valid_a, valid_b;
    wire [23:0] data_a, data_b;
    signalforge_top generated(.in_ready(ready_a),.out_valid(valid_a),
                               .out_data(data_a),.*);
    baseline independent(.in_ready(ready_b),.out_valid(valid_b),
                         .out_data(data_b),.*);
    assign mismatch = (ready_a != ready_b) || (valid_a != valid_b) ||
                      (valid_a && data_a != data_b);
endmodule
