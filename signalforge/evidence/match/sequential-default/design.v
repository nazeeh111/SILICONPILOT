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

    wire [23:0] _90;
    wire [3:0] _87;
    wire [19:0] _45;
    wire [5:0] _71;
    wire [5:0] _70;
    wire [5:0] _69;
    wire [5:0] _68;
    wire [5:0] _67;
    wire [5:0] _66;
    reg [5:0] _72;
    wire [7:0] _63;
    reg [7:0] _64;
    reg [7:0] _61;
    reg [7:0] _58;
    reg [7:0] _55;
    reg [7:0] _52;
    reg [7:0] _49;
    reg [7:0] _65;
    wire [13:0] _73;
    wire _74;
    wire [1:0] _75;
    wire [3:0] _76;
    wire [5:0] _77;
    wire [19:0] _78;
    reg [19:0] _81;
    wire [19:0] _82;
    wire _42;
    wire [4:0] _38;
    wire _39;
    wire _40;
    reg _43;
    wire [19:0] _83;
    wire [19:0] _85;
    wire [19:0] _2;
    reg [19:0] _46;
    wire [19:0] _86;
    wire [23:0] _88;
    reg [23:0] _91;
    wire [1:0] _130;
    wire _131;
    wire [1:0] _96;
    wire [1:0] _103;
    wire gnd;
    wire [1:0] _101;
    wire [1:0] _102;
    wire [1:0] _104;
    wire [1:0] _6;
    reg [1:0] _95;
    wire _97;
    wire _98;
    wire _92;
    wire _99;
    wire _105;
    wire _7;
    wire _132;
    wire [4:0] _110;
    wire vdd;
    wire [4:0] _36;
    wire [4:0] _107;
    wire [4:0] _108;
    wire [4:0] _109;
    wire [4:0] _8;
    reg [4:0] _37;
    wire _111;
    wire _112;
    reg _115;
    wire _9;
    wire _135;
    wire _136;
    wire _26;
    wire [3:0] _118;
    wire [3:0] _119;
    wire _117;
    wire [3:0] _121;
    wire [3:0] _10;
    reg [3:0] _27;
    wire _29;
    wire [4:0] _125;
    wire _123;
    wire [4:0] _126;
    wire [4:0] _12;
    reg [4:0] _20;
    wire _22;
    wire _134;
    wire _14;
    wire _23;
    wire _30;
    wire _137;
    wire _15;
    reg _34;
    wire _128;
    wire _127;
    wire _129;
    wire _133;
    assign _90 = 24'b000000000000000000000000;
    assign _87 = 4'b0000;
    assign _45 = 20'b00000000000000000000;
    assign _71 = 6'b000111;
    assign _70 = 6'b111101;
    assign _69 = 6'b000101;
    assign _68 = 6'b000010;
    assign _67 = 6'b111011;
    assign _66 = 6'b000100;
    always @* begin
        case (_37)
        0:
            _72 <= _66;
        1:
            _72 <= _67;
        2:
            _72 <= _68;
        3:
            _72 <= _69;
        4:
            _72 <= _70;
        default:
            _72 <= _71;
        endcase
    end
    assign _63 = 8'b00000000;
    always @(posedge clk) begin
        if (rst)
            _64 <= _63;
        else
            if (_14)
                _64 <= _61;
    end
    always @(posedge clk) begin
        if (rst)
            _61 <= _63;
        else
            if (_14)
                _61 <= _58;
    end
    always @(posedge clk) begin
        if (rst)
            _58 <= _63;
        else
            if (_14)
                _58 <= _55;
    end
    always @(posedge clk) begin
        if (rst)
            _55 <= _63;
        else
            if (_14)
                _55 <= _52;
    end
    always @(posedge clk) begin
        if (rst)
            _52 <= _63;
        else
            if (_14)
                _52 <= _49;
    end
    always @(posedge clk) begin
        if (rst)
            _49 <= _63;
        else
            if (_14)
                _49 <= in_data;
    end
    always @* begin
        case (_37)
        0:
            _65 <= _49;
        1:
            _65 <= _52;
        2:
            _65 <= _55;
        3:
            _65 <= _58;
        4:
            _65 <= _61;
        default:
            _65 <= _64;
        endcase
    end
    assign _73 = $signed(_65) * $signed(_72);
    assign _74 = _73[13:13];
    assign _75 = { _74,
                   _74 };
    assign _76 = { _75,
                   _75 };
    assign _77 = { _76,
                   _75 };
    assign _78 = { _77,
                   _73 };
    always @(posedge clk) begin
        if (rst)
            _81 <= _45;
        else
            _81 <= _78;
    end
    assign _82 = _46 + _81;
    assign _42 = 1'b0;
    assign _38 = 5'b00110;
    assign _39 = _37 < _38;
    assign _40 = _34 & _39;
    always @(posedge clk) begin
        if (rst)
            _43 <= _42;
        else
            _43 <= _40;
    end
    assign _83 = _43 ? _82 : _46;
    assign _85 = _30 ? _45 : _83;
    assign _2 = _85;
    always @(posedge clk) begin
        if (rst)
            _46 <= _45;
        else
            _46 <= _2;
    end
    assign _86 = _46 + _81;
    assign _88 = { _86,
                   _87 };
    always @(posedge clk) begin
        if (rst)
            _91 <= _90;
        else
            if (_9)
                _91 <= _88;
    end
    assign _130 = 2'b01;
    assign _131 = _95 < _130;
    assign _96 = 2'b00;
    assign _103 = { gnd,
                    _7 };
    assign gnd = 1'b0;
    assign _101 = { gnd,
                    _9 };
    assign _102 = _95 + _101;
    assign _104 = _102 - _103;
    assign _6 = _104;
    always @(posedge clk) begin
        if (rst)
            _95 <= _96;
        else
            _95 <= _6;
    end
    assign _97 = _95 == _96;
    assign _98 = ~ _97;
    assign _92 = ~ rst;
    assign _99 = _92 & _98;
    assign _105 = _99 & out_ready;
    assign _7 = _105;
    assign _132 = _7 | _131;
    assign _110 = 5'b00101;
    assign vdd = 1'b1;
    assign _36 = 5'b00000;
    assign _107 = 5'b00001;
    assign _108 = _37 + _107;
    assign _109 = _34 ? _108 : _36;
    assign _8 = _109;
    always @(posedge clk) begin
        if (rst)
            _37 <= _36;
        else
            _37 <= _8;
    end
    assign _111 = _37 == _110;
    assign _112 = _34 & _111;
    always @(posedge clk) begin
        if (rst)
            _115 <= _42;
        else
            _115 <= _112;
    end
    assign _9 = _115;
    assign _135 = ~ _9;
    assign _136 = _34 & _135;
    assign _26 = _14 & _22;
    assign _118 = 4'b0001;
    assign _119 = _27 - _118;
    assign _117 = _27 == _87;
    assign _121 = _117 ? _87 : _119;
    assign _10 = _121;
    always @(posedge clk) begin
        if (rst)
            _27 <= _87;
        else
            if (_26)
                _27 <= _10;
    end
    assign _29 = _27 == _87;
    assign _125 = _20 + _107;
    assign _123 = _20 == _110;
    assign _126 = _123 ? _20 : _125;
    assign _12 = _126;
    always @(posedge clk) begin
        if (rst)
            _20 <= _36;
        else
            if (_14)
                _20 <= _12;
    end
    assign _22 = _20 == _110;
    assign _134 = _133 & in_valid;
    assign _14 = _134;
    assign _23 = _14 & _22;
    assign _30 = _23 & _29;
    assign _137 = _30 | _136;
    assign _15 = _137;
    always @(posedge clk) begin
        if (rst)
            _34 <= _42;
        else
            _34 <= _15;
    end
    assign _128 = ~ _34;
    assign _127 = ~ rst;
    assign _129 = _127 & _128;
    assign _133 = _129 & _132;
    assign in_ready = _133;
    assign out_valid = _99;
    assign out_data = _91;

endmodule
