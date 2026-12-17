module signalforge_top (
    in_data,
    out_ready,
    clk,
    in_valid,
    rst,
    in_ready,
    out_valid,
    out_data
);

    input [7:0] in_data;
    input out_ready;
    input clk;
    input in_valid;
    input rst;
    output in_ready;
    output out_valid;
    output [23:0] out_data;

    wire [23:0] _94;
    wire [2:0] _91;
    wire [20:0] _45;
    wire [6:0] _75;
    wire [6:0] _74;
    wire [6:0] _73;
    wire [6:0] _72;
    reg [6:0] _76;
    wire [7:0] _66;
    reg [7:0] _67;
    reg [7:0] _64;
    reg [7:0] _61;
    reg [7:0] _58;
    reg [7:0] _55;
    reg [7:0] _52;
    reg [7:0] _49;
    reg [7:0] _68;
    wire [14:0] _77;
    wire _78;
    wire [1:0] _79;
    wire [3:0] _80;
    wire [5:0] _81;
    wire [20:0] _82;
    reg [20:0] _85;
    wire [20:0] _86;
    wire _42;
    wire [4:0] _38;
    wire _39;
    wire _40;
    reg _43;
    wire [20:0] _87;
    wire [20:0] _89;
    wire [20:0] _2;
    reg [20:0] _46;
    wire [20:0] _90;
    wire [23:0] _92;
    reg [23:0] _95;
    wire [1:0] _134;
    wire _135;
    wire [1:0] _100;
    wire [1:0] _107;
    wire gnd;
    wire [1:0] _105;
    wire [1:0] _106;
    wire [1:0] _108;
    wire [1:0] _6;
    reg [1:0] _99;
    wire _101;
    wire _102;
    wire _96;
    wire _103;
    wire _109;
    wire _7;
    wire _136;
    wire [4:0] _114;
    wire vdd;
    wire [4:0] _36;
    wire [4:0] _111;
    wire [4:0] _112;
    wire [4:0] _113;
    wire [4:0] _8;
    reg [4:0] _37;
    wire _115;
    wire _116;
    reg _119;
    wire _9;
    wire _139;
    wire _140;
    wire [3:0] _28;
    wire _26;
    wire [3:0] _124;
    wire [3:0] _122;
    wire [3:0] _123;
    wire _121;
    wire [3:0] _125;
    wire [3:0] _10;
    reg [3:0] _27;
    wire _29;
    wire [4:0] _129;
    wire _127;
    wire [4:0] _130;
    wire [4:0] _12;
    reg [4:0] _20;
    wire _22;
    wire _138;
    wire _14;
    wire _23;
    wire _30;
    wire _141;
    wire _15;
    reg _34;
    wire _132;
    wire _131;
    wire _133;
    wire _137;
    assign _94 = 24'b000000000000000000000000;
    assign _91 = 3'b000;
    assign _45 = 21'b000000000000000000000;
    assign _75 = 7'b1111111;
    assign _74 = 7'b0000011;
    assign _73 = 7'b0000111;
    assign _72 = 7'b0001111;
    always @* begin
        case (_37)
        0:
            _76 <= _75;
        1:
            _76 <= _74;
        2:
            _76 <= _73;
        3:
            _76 <= _72;
        4:
            _76 <= _73;
        5:
            _76 <= _74;
        default:
            _76 <= _75;
        endcase
    end
    assign _66 = 8'b00000000;
    always @(posedge clk) begin
        if (rst)
            _67 <= _66;
        else
            if (_14)
                _67 <= _64;
    end
    always @(posedge clk) begin
        if (rst)
            _64 <= _66;
        else
            if (_14)
                _64 <= _61;
    end
    always @(posedge clk) begin
        if (rst)
            _61 <= _66;
        else
            if (_14)
                _61 <= _58;
    end
    always @(posedge clk) begin
        if (rst)
            _58 <= _66;
        else
            if (_14)
                _58 <= _55;
    end
    always @(posedge clk) begin
        if (rst)
            _55 <= _66;
        else
            if (_14)
                _55 <= _52;
    end
    always @(posedge clk) begin
        if (rst)
            _52 <= _66;
        else
            if (_14)
                _52 <= _49;
    end
    always @(posedge clk) begin
        if (rst)
            _49 <= _66;
        else
            if (_14)
                _49 <= in_data;
    end
    always @* begin
        case (_37)
        0:
            _68 <= _49;
        1:
            _68 <= _52;
        2:
            _68 <= _55;
        3:
            _68 <= _58;
        4:
            _68 <= _61;
        5:
            _68 <= _64;
        default:
            _68 <= _67;
        endcase
    end
    assign _77 = $signed(_68) * $signed(_76);
    assign _78 = _77[14:14];
    assign _79 = { _78,
                   _78 };
    assign _80 = { _79,
                   _79 };
    assign _81 = { _80,
                   _79 };
    assign _82 = { _81,
                   _77 };
    always @(posedge clk) begin
        if (rst)
            _85 <= _45;
        else
            _85 <= _82;
    end
    assign _86 = _46 + _85;
    assign _42 = 1'b0;
    assign _38 = 5'b00111;
    assign _39 = _37 < _38;
    assign _40 = _34 & _39;
    always @(posedge clk) begin
        if (rst)
            _43 <= _42;
        else
            _43 <= _40;
    end
    assign _87 = _43 ? _86 : _46;
    assign _89 = _30 ? _45 : _87;
    assign _2 = _89;
    always @(posedge clk) begin
        if (rst)
            _46 <= _45;
        else
            _46 <= _2;
    end
    assign _90 = _46 + _85;
    assign _92 = { _90,
                   _91 };
    always @(posedge clk) begin
        if (rst)
            _95 <= _94;
        else
            if (_9)
                _95 <= _92;
    end
    assign _134 = 2'b01;
    assign _135 = _99 < _134;
    assign _100 = 2'b00;
    assign _107 = { gnd,
                    _7 };
    assign gnd = 1'b0;
    assign _105 = { gnd,
                    _9 };
    assign _106 = _99 + _105;
    assign _108 = _106 - _107;
    assign _6 = _108;
    always @(posedge clk) begin
        if (rst)
            _99 <= _100;
        else
            _99 <= _6;
    end
    assign _101 = _99 == _100;
    assign _102 = ~ _101;
    assign _96 = ~ rst;
    assign _103 = _96 & _102;
    assign _109 = _103 & out_ready;
    assign _7 = _109;
    assign _136 = _7 | _135;
    assign _114 = 5'b00110;
    assign vdd = 1'b1;
    assign _36 = 5'b00000;
    assign _111 = 5'b00001;
    assign _112 = _37 + _111;
    assign _113 = _34 ? _112 : _36;
    assign _8 = _113;
    always @(posedge clk) begin
        if (rst)
            _37 <= _36;
        else
            _37 <= _8;
    end
    assign _115 = _37 == _114;
    assign _116 = _34 & _115;
    always @(posedge clk) begin
        if (rst)
            _119 <= _42;
        else
            _119 <= _116;
    end
    assign _9 = _119;
    assign _139 = ~ _9;
    assign _140 = _34 & _139;
    assign _28 = 4'b0000;
    assign _26 = _14 & _22;
    assign _124 = 4'b0010;
    assign _122 = 4'b0001;
    assign _123 = _27 - _122;
    assign _121 = _27 == _28;
    assign _125 = _121 ? _124 : _123;
    assign _10 = _125;
    always @(posedge clk) begin
        if (rst)
            _27 <= _28;
        else
            if (_26)
                _27 <= _10;
    end
    assign _29 = _27 == _28;
    assign _129 = _20 + _111;
    assign _127 = _20 == _114;
    assign _130 = _127 ? _20 : _129;
    assign _12 = _130;
    always @(posedge clk) begin
        if (rst)
            _20 <= _36;
        else
            if (_14)
                _20 <= _12;
    end
    assign _22 = _20 == _114;
    assign _138 = _137 & in_valid;
    assign _14 = _138;
    assign _23 = _14 & _22;
    assign _30 = _23 & _29;
    assign _141 = _30 | _140;
    assign _15 = _141;
    always @(posedge clk) begin
        if (rst)
            _34 <= _42;
        else
            _34 <= _15;
    end
    assign _132 = ~ _34;
    assign _131 = ~ rst;
    assign _133 = _131 & _132;
    assign _137 = _133 & _136;
    assign in_ready = _137;
    assign out_valid = _103;
    assign out_data = _95;

endmodule
