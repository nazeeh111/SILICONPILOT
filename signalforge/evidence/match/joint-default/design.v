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

    wire [23:0] _84;
    wire [3:0] _81;
    wire [19:0] _42;
    wire [5:0] _68;
    wire [5:0] _67;
    wire [5:0] _66;
    wire [5:0] _65;
    wire [5:0] _64;
    wire [5:0] _63;
    reg [5:0] _69;
    wire [7:0] _60;
    reg [7:0] _61;
    reg [7:0] _58;
    reg [7:0] _55;
    reg [7:0] _52;
    reg [7:0] _49;
    reg [7:0] _46;
    reg [7:0] _62;
    wire [13:0] _70;
    wire _71;
    wire [1:0] _72;
    wire [3:0] _73;
    wire [5:0] _74;
    wire [19:0] _75;
    wire [19:0] _76;
    wire [4:0] _38;
    wire _39;
    wire _40;
    wire [19:0] _77;
    wire [19:0] _79;
    wire [19:0] _2;
    reg [19:0] _43;
    wire [19:0] _80;
    wire [23:0] _82;
    reg [23:0] _85;
    wire [1:0] _121;
    wire _122;
    wire [1:0] _90;
    wire [1:0] _97;
    wire gnd;
    wire [1:0] _95;
    wire [1:0] _96;
    wire [1:0] _98;
    wire [1:0] _6;
    reg [1:0] _89;
    wire _91;
    wire _92;
    wire _86;
    wire _93;
    wire _99;
    wire _7;
    wire _123;
    wire _32;
    wire [4:0] _104;
    wire vdd;
    wire [4:0] _36;
    wire [4:0] _101;
    wire [4:0] _102;
    wire [4:0] _103;
    wire [4:0] _8;
    reg [4:0] _37;
    wire _105;
    wire _106;
    wire _9;
    wire _126;
    wire _127;
    wire _26;
    wire [3:0] _109;
    wire [3:0] _110;
    wire _108;
    wire [3:0] _112;
    wire [3:0] _10;
    reg [3:0] _27;
    wire _29;
    wire [4:0] _116;
    wire _114;
    wire [4:0] _117;
    wire [4:0] _12;
    reg [4:0] _20;
    wire _22;
    wire _125;
    wire _14;
    wire _23;
    wire _30;
    wire _128;
    wire _15;
    reg _34;
    wire _119;
    wire _118;
    wire _120;
    wire _124;
    assign _84 = 24'b000000000000000000000000;
    assign _81 = 4'b0000;
    assign _42 = 20'b00000000000000000000;
    assign _68 = 6'b000111;
    assign _67 = 6'b111101;
    assign _66 = 6'b000101;
    assign _65 = 6'b000010;
    assign _64 = 6'b111011;
    assign _63 = 6'b000100;
    always @* begin
        case (_37)
        0:
            _69 <= _63;
        1:
            _69 <= _64;
        2:
            _69 <= _65;
        3:
            _69 <= _66;
        4:
            _69 <= _67;
        default:
            _69 <= _68;
        endcase
    end
    assign _60 = 8'b00000000;
    always @(posedge clk) begin
        if (rst)
            _61 <= _60;
        else
            if (_14)
                _61 <= _58;
    end
    always @(posedge clk) begin
        if (rst)
            _58 <= _60;
        else
            if (_14)
                _58 <= _55;
    end
    always @(posedge clk) begin
        if (rst)
            _55 <= _60;
        else
            if (_14)
                _55 <= _52;
    end
    always @(posedge clk) begin
        if (rst)
            _52 <= _60;
        else
            if (_14)
                _52 <= _49;
    end
    always @(posedge clk) begin
        if (rst)
            _49 <= _60;
        else
            if (_14)
                _49 <= _46;
    end
    always @(posedge clk) begin
        if (rst)
            _46 <= _60;
        else
            if (_14)
                _46 <= in_data;
    end
    always @* begin
        case (_37)
        0:
            _62 <= _46;
        1:
            _62 <= _49;
        2:
            _62 <= _52;
        3:
            _62 <= _55;
        4:
            _62 <= _58;
        default:
            _62 <= _61;
        endcase
    end
    assign _70 = $signed(_62) * $signed(_69);
    assign _71 = _70[13:13];
    assign _72 = { _71,
                   _71 };
    assign _73 = { _72,
                   _72 };
    assign _74 = { _73,
                   _72 };
    assign _75 = { _74,
                   _70 };
    assign _76 = _43 + _75;
    assign _38 = 5'b00110;
    assign _39 = _37 < _38;
    assign _40 = _34 & _39;
    assign _77 = _40 ? _76 : _43;
    assign _79 = _30 ? _42 : _77;
    assign _2 = _79;
    always @(posedge clk) begin
        if (rst)
            _43 <= _42;
        else
            _43 <= _2;
    end
    assign _80 = _43 + _75;
    assign _82 = { _80,
                   _81 };
    always @(posedge clk) begin
        if (rst)
            _85 <= _84;
        else
            if (_9)
                _85 <= _82;
    end
    assign _121 = 2'b01;
    assign _122 = _89 < _121;
    assign _90 = 2'b00;
    assign _97 = { gnd,
                   _7 };
    assign gnd = 1'b0;
    assign _95 = { gnd,
                   _9 };
    assign _96 = _89 + _95;
    assign _98 = _96 - _97;
    assign _6 = _98;
    always @(posedge clk) begin
        if (rst)
            _89 <= _90;
        else
            _89 <= _6;
    end
    assign _91 = _89 == _90;
    assign _92 = ~ _91;
    assign _86 = ~ rst;
    assign _93 = _86 & _92;
    assign _99 = _93 & out_ready;
    assign _7 = _99;
    assign _123 = _7 | _122;
    assign _32 = 1'b0;
    assign _104 = 5'b00101;
    assign vdd = 1'b1;
    assign _36 = 5'b00000;
    assign _101 = 5'b00001;
    assign _102 = _37 + _101;
    assign _103 = _34 ? _102 : _36;
    assign _8 = _103;
    always @(posedge clk) begin
        if (rst)
            _37 <= _36;
        else
            _37 <= _8;
    end
    assign _105 = _37 == _104;
    assign _106 = _34 & _105;
    assign _9 = _106;
    assign _126 = ~ _9;
    assign _127 = _34 & _126;
    assign _26 = _14 & _22;
    assign _109 = 4'b0001;
    assign _110 = _27 - _109;
    assign _108 = _27 == _81;
    assign _112 = _108 ? _81 : _110;
    assign _10 = _112;
    always @(posedge clk) begin
        if (rst)
            _27 <= _81;
        else
            if (_26)
                _27 <= _10;
    end
    assign _29 = _27 == _81;
    assign _116 = _20 + _101;
    assign _114 = _20 == _104;
    assign _117 = _114 ? _20 : _116;
    assign _12 = _117;
    always @(posedge clk) begin
        if (rst)
            _20 <= _36;
        else
            if (_14)
                _20 <= _12;
    end
    assign _22 = _20 == _104;
    assign _125 = _124 & in_valid;
    assign _14 = _125;
    assign _23 = _14 & _22;
    assign _30 = _23 & _29;
    assign _128 = _30 | _127;
    assign _15 = _128;
    always @(posedge clk) begin
        if (rst)
            _34 <= _32;
        else
            _34 <= _15;
    end
    assign _119 = ~ _34;
    assign _118 = ~ rst;
    assign _120 = _118 & _119;
    assign _124 = _120 & _123;
    assign in_ready = _124;
    assign out_valid = _93;
    assign out_data = _85;

endmodule
