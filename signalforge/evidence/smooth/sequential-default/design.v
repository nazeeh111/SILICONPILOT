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

    wire [23:0] _86;
    wire [4:0] _83;
    wire [18:0] _45;
    wire [4:0] _67;
    wire [4:0] _66;
    reg [4:0] _68;
    wire [7:0] _60;
    reg [7:0] _61;
    reg [7:0] _58;
    reg [7:0] _55;
    reg [7:0] _52;
    reg [7:0] _49;
    reg [7:0] _62;
    wire [12:0] _69;
    wire _70;
    wire [1:0] _71;
    wire [3:0] _72;
    wire [5:0] _73;
    wire [18:0] _74;
    reg [18:0] _77;
    wire [18:0] _78;
    wire _42;
    wire [4:0] _38;
    wire _39;
    wire _40;
    reg _43;
    wire [18:0] _79;
    wire [18:0] _81;
    wire [18:0] _2;
    reg [18:0] _46;
    wire [18:0] _82;
    wire [23:0] _84;
    reg [23:0] _87;
    wire [1:0] _126;
    wire _127;
    wire [1:0] _92;
    wire [1:0] _99;
    wire gnd;
    wire [1:0] _97;
    wire [1:0] _98;
    wire [1:0] _100;
    wire [1:0] _6;
    reg [1:0] _91;
    wire _93;
    wire _94;
    wire _88;
    wire _95;
    wire _101;
    wire _7;
    wire _128;
    wire [4:0] _106;
    wire vdd;
    wire [4:0] _104;
    wire [4:0] _105;
    wire [4:0] _8;
    reg [4:0] _37;
    wire _107;
    wire _108;
    reg _111;
    wire _9;
    wire _131;
    wire _132;
    wire [3:0] _28;
    wire _26;
    wire [3:0] _114;
    wire [3:0] _115;
    wire _113;
    wire [3:0] _117;
    wire [3:0] _10;
    reg [3:0] _27;
    wire _29;
    wire [4:0] _121;
    wire _119;
    wire [4:0] _122;
    wire [4:0] _12;
    reg [4:0] _20;
    wire _22;
    wire _130;
    wire _14;
    wire _23;
    wire _30;
    wire _133;
    wire _15;
    reg _34;
    wire _124;
    wire _123;
    wire _125;
    wire _129;
    assign _86 = 24'b000000000000000000000000;
    assign _83 = 5'b00000;
    assign _45 = 19'b0000000000000000000;
    assign _67 = 5'b00001;
    assign _66 = 5'b00010;
    always @* begin
        case (_37)
        0:
            _68 <= _67;
        1:
            _68 <= _66;
        2:
            _68 <= _66;
        3:
            _68 <= _66;
        default:
            _68 <= _67;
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
                _49 <= in_data;
    end
    always @* begin
        case (_37)
        0:
            _62 <= _49;
        1:
            _62 <= _52;
        2:
            _62 <= _55;
        3:
            _62 <= _58;
        default:
            _62 <= _61;
        endcase
    end
    assign _69 = $signed(_62) * $signed(_68);
    assign _70 = _69[12:12];
    assign _71 = { _70,
                   _70 };
    assign _72 = { _71,
                   _71 };
    assign _73 = { _72,
                   _71 };
    assign _74 = { _73,
                   _69 };
    always @(posedge clk) begin
        if (rst)
            _77 <= _45;
        else
            _77 <= _74;
    end
    assign _78 = _46 + _77;
    assign _42 = 1'b0;
    assign _38 = 5'b00101;
    assign _39 = _37 < _38;
    assign _40 = _34 & _39;
    always @(posedge clk) begin
        if (rst)
            _43 <= _42;
        else
            _43 <= _40;
    end
    assign _79 = _43 ? _78 : _46;
    assign _81 = _30 ? _45 : _79;
    assign _2 = _81;
    always @(posedge clk) begin
        if (rst)
            _46 <= _45;
        else
            _46 <= _2;
    end
    assign _82 = _46 + _77;
    assign _84 = { _82,
                   _83 };
    always @(posedge clk) begin
        if (rst)
            _87 <= _86;
        else
            if (_9)
                _87 <= _84;
    end
    assign _126 = 2'b01;
    assign _127 = _91 < _126;
    assign _92 = 2'b00;
    assign _99 = { gnd,
                   _7 };
    assign gnd = 1'b0;
    assign _97 = { gnd,
                   _9 };
    assign _98 = _91 + _97;
    assign _100 = _98 - _99;
    assign _6 = _100;
    always @(posedge clk) begin
        if (rst)
            _91 <= _92;
        else
            _91 <= _6;
    end
    assign _93 = _91 == _92;
    assign _94 = ~ _93;
    assign _88 = ~ rst;
    assign _95 = _88 & _94;
    assign _101 = _95 & out_ready;
    assign _7 = _101;
    assign _128 = _7 | _127;
    assign _106 = 5'b00100;
    assign vdd = 1'b1;
    assign _104 = _37 + _67;
    assign _105 = _34 ? _104 : _83;
    assign _8 = _105;
    always @(posedge clk) begin
        if (rst)
            _37 <= _83;
        else
            _37 <= _8;
    end
    assign _107 = _37 == _106;
    assign _108 = _34 & _107;
    always @(posedge clk) begin
        if (rst)
            _111 <= _42;
        else
            _111 <= _108;
    end
    assign _9 = _111;
    assign _131 = ~ _9;
    assign _132 = _34 & _131;
    assign _28 = 4'b0000;
    assign _26 = _14 & _22;
    assign _114 = 4'b0001;
    assign _115 = _27 - _114;
    assign _113 = _27 == _28;
    assign _117 = _113 ? _28 : _115;
    assign _10 = _117;
    always @(posedge clk) begin
        if (rst)
            _27 <= _28;
        else
            if (_26)
                _27 <= _10;
    end
    assign _29 = _27 == _28;
    assign _121 = _20 + _67;
    assign _119 = _20 == _106;
    assign _122 = _119 ? _20 : _121;
    assign _12 = _122;
    always @(posedge clk) begin
        if (rst)
            _20 <= _83;
        else
            if (_14)
                _20 <= _12;
    end
    assign _22 = _20 == _106;
    assign _130 = _129 & in_valid;
    assign _14 = _130;
    assign _23 = _14 & _22;
    assign _30 = _23 & _29;
    assign _133 = _30 | _132;
    assign _15 = _133;
    always @(posedge clk) begin
        if (rst)
            _34 <= _42;
        else
            _34 <= _15;
    end
    assign _124 = ~ _34;
    assign _123 = ~ rst;
    assign _125 = _123 & _124;
    assign _129 = _125 & _128;
    assign in_ready = _129;
    assign out_valid = _95;
    assign out_data = _87;

endmodule
