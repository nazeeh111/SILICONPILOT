// Independent fully parallel baseline. Instantiate with params.vh from check.py.
module signalforge_top(input clk, rst, in_valid, out_ready,
    input signed [7:0] in_data, output in_ready, out_valid,
    output signed [23:0] out_data);
    `include "params.vh"
    reg signed [7:0] history [0:N-1];
    reg signed [23:0] result;
    reg pending, full;
    integer countdown, i;
    assign in_ready = !rst && !pending && (!full || out_ready);
    assign out_valid = !rst && full;
    assign out_data = result;
    reg signed [23:0] sum;
    integer j;
    always @* begin
        sum = 0;
        for (j=0; j<N; j=j+1)
            sum = sum + history[j]*tap(j);
    end
    always @(posedge clk) begin
        if (rst) begin
            countdown <= N;
            pending <= 0;
            full <= 0;
            for (i=0; i<N; i=i+1) history[i] <= 0;
        end else begin
            if (out_ready) full <= 0;
            pending <= 0;
            if (pending) begin
                result <= sum;
                full <= 1;
            end
            if (in_ready && in_valid) begin
                history[0] <= in_data;
                for (i=1; i<N; i=i+1) history[i] <= history[i-1];
                pending <= countdown == 1;
                countdown <= countdown == 1 ? D : countdown-1;
            end
        end
    end
endmodule
