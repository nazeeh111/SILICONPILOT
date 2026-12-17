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

    wire [23:0] _88;
    wire [2:0] _85;
    wire [20:0] _42;
    wire [6:0] _72;
    wire [6:0] _71;
    wire [6:0] _70;
    wire [6:0] _69;
    reg [6:0] _73;
    wire [7:0] _63;
    reg [7:0] _64;
    reg [7:0] _61;
    reg [7:0] _58;
    reg [7:0] _55;
    reg [7:0] _52;
    reg [7:0] _49;
    reg [7:0] _46;
    reg [7:0] _65;
    wire [14:0] _74;
    wire _75;
    wire [1:0] _76;
    wire [3:0] _77;
    wire [5:0] _78;
    wire [20:0] _79;
    wire [20:0] _80;
    wire [4:0] _38;
    wire _39;
    wire _40;
    wire [20:0] _81;
    wire [20:0] _83;
    wire [20:0] _2;
    reg [20:0] _43;
    wire [20:0] _84;
    wire [23:0] _86;
    reg [23:0] _89;
    wire [1:0] _125;
    wire _126;
    wire [1:0] _94;
    wire [1:0] _101;
    wire gnd;
    wire [1:0] _99;
    wire [1:0] _100;
    wire [1:0] _102;
    wire [1:0] _6;
    reg [1:0] _93;
    wire _95;
    wire _96;
    wire _90;
    wire _97;
    wire _103;
    wire _7;
    wire _127;
    wire _32;
    wire [4:0] _108;
    wire vdd;
    wire [4:0] _36;
    wire [4:0] _105;
    wire [4:0] _106;
    wire [4:0] _107;
    wire [4:0] _8;
    reg [4:0] _37;
    wire _109;
    wire _110;
    wire _9;
    wire _130;
    wire _131;
    wire [3:0] _28;
    wire _26;
    wire [3:0] _115;
    wire [3:0] _113;
    wire [3:0] _114;
    wire _112;
    wire [3:0] _116;
    wire [3:0] _10;
    reg [3:0] _27;
    wire _29;
    wire [4:0] _120;
    wire _118;
    wire [4:0] _121;
    wire [4:0] _12;
    reg [4:0] _20;
    wire _22;
    wire _129;
    wire _14;
    wire _23;
    wire _30;
    wire _132;
    wire _15;
    reg _34;
    wire _123;
    wire _122;
    wire _124;
    wire _128;
    assign _88 = 24'b000000000000000000000000;
    assign _85 = 3'b000;
    assign _42 = 21'b000000000000000000000;
    assign _72 = 7'b1111111;
    assign _71 = 7'b0000011;
    assign _70 = 7'b0000111;
    assign _69 = 7'b0001111;
    always @* begin
        case (_37)
        0:
            _73 <= _72;
        1:
            _73 <= _71;
        2:
            _73 <= _70;
        3:
            _73 <= _69;
        4:
            _73 <= _70;
        5:
            _73 <= _71;
        default:
            _73 <= _72;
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
                _49 <= _46;
    end
    always @(posedge clk) begin
        if (rst)
            _46 <= _63;
        else
            if (_14)
                _46 <= in_data;
    end
    always @* begin
        case (_37)
        0:
            _65 <= _46;
        1:
            _65 <= _49;
        2:
            _65 <= _52;
        3:
            _65 <= _55;
        4:
            _65 <= _58;
        5:
            _65 <= _61;
        default:
            _65 <= _64;
        endcase
    end
    assign _74 = $signed(_65) * $signed(_73);
    assign _75 = _74[14:14];
    assign _76 = { _75,
                   _75 };
    assign _77 = { _76,
                   _76 };
    assign _78 = { _77,
                   _76 };
    assign _79 = { _78,
                   _74 };
    assign _80 = _43 + _79;
    assign _38 = 5'b00111;
    assign _39 = _37 < _38;
    assign _40 = _34 & _39;
    assign _81 = _40 ? _80 : _43;
    assign _83 = _30 ? _42 : _81;
    assign _2 = _83;
    always @(posedge clk) begin
        if (rst)
            _43 <= _42;
        else
            _43 <= _2;
    end
    assign _84 = _43 + _79;
    assign _86 = { _84,
                   _85 };
    always @(posedge clk) begin
        if (rst)
            _89 <= _88;
        else
            if (_9)
                _89 <= _86;
    end
    assign _125 = 2'b01;
    assign _126 = _93 < _125;
    assign _94 = 2'b00;
    assign _101 = { gnd,
                    _7 };
    assign gnd = 1'b0;
    assign _99 = { gnd,
                   _9 };
    assign _100 = _93 + _99;
    assign _102 = _100 - _101;
    assign _6 = _102;
    always @(posedge clk) begin
        if (rst)
            _93 <= _94;
        else
            _93 <= _6;
    end
    assign _95 = _93 == _94;
    assign _96 = ~ _95;
    assign _90 = ~ rst;
    assign _97 = _90 & _96;
    assign _103 = _97 & out_ready;
    assign _7 = _103;
    assign _127 = _7 | _126;
    assign _32 = 1'b0;
    assign _108 = 5'b00110;
    assign vdd = 1'b1;
    assign _36 = 5'b00000;
    assign _105 = 5'b00001;
    assign _106 = _37 + _105;
    assign _107 = _34 ? _106 : _36;
    assign _8 = _107;
    always @(posedge clk) begin
        if (rst)
            _37 <= _36;
        else
            _37 <= _8;
    end
    assign _109 = _37 == _108;
    assign _110 = _34 & _109;
    assign _9 = _110;
    assign _130 = ~ _9;
    assign _131 = _34 & _130;
    assign _28 = 4'b0000;
    assign _26 = _14 & _22;
    assign _115 = 4'b0010;
    assign _113 = 4'b0001;
    assign _114 = _27 - _113;
    assign _112 = _27 == _28;
    assign _116 = _112 ? _115 : _114;
    assign _10 = _116;
    always @(posedge clk) begin
        if (rst)
            _27 <= _28;
        else
            if (_26)
                _27 <= _10;
    end
    assign _29 = _27 == _28;
    assign _120 = _20 + _105;
    assign _118 = _20 == _108;
    assign _121 = _118 ? _20 : _120;
    assign _12 = _121;
    always @(posedge clk) begin
        if (rst)
            _20 <= _36;
        else
            if (_14)
                _20 <= _12;
    end
    assign _22 = _20 == _108;
    assign _129 = _128 & in_valid;
    assign _14 = _129;
    assign _23 = _14 & _22;
    assign _30 = _23 & _29;
    assign _132 = _30 | _131;
    assign _15 = _132;
    always @(posedge clk) begin
        if (rst)
            _34 <= _32;
        else
            _34 <= _15;
    end
    assign _123 = ~ _34;
    assign _122 = ~ rst;
    assign _124 = _122 & _123;
    assign _128 = _124 & _127;
    assign in_ready = _128;
    assign out_valid = _97;
    assign out_data = _89;

endmodule
