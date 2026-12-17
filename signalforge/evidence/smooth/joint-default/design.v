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

    wire [23:0] _80;
    wire [4:0] _77;
    wire [18:0] _42;
    wire [4:0] _64;
    wire [4:0] _63;
    reg [4:0] _65;
    wire [7:0] _57;
    reg [7:0] _58;
    reg [7:0] _55;
    reg [7:0] _52;
    reg [7:0] _49;
    reg [7:0] _46;
    reg [7:0] _59;
    wire [12:0] _66;
    wire _67;
    wire [1:0] _68;
    wire [3:0] _69;
    wire [5:0] _70;
    wire [18:0] _71;
    wire [18:0] _72;
    wire [4:0] _38;
    wire _39;
    wire _40;
    wire [18:0] _73;
    wire [18:0] _75;
    wire [18:0] _2;
    reg [18:0] _43;
    wire [18:0] _76;
    wire [23:0] _78;
    reg [23:0] _81;
    wire [1:0] _117;
    wire _118;
    wire [1:0] _86;
    wire [1:0] _93;
    wire gnd;
    wire [1:0] _91;
    wire [1:0] _92;
    wire [1:0] _94;
    wire [1:0] _6;
    reg [1:0] _85;
    wire _87;
    wire _88;
    wire _82;
    wire _89;
    wire _95;
    wire _7;
    wire _119;
    wire _32;
    wire [4:0] _100;
    wire vdd;
    wire [4:0] _98;
    wire [4:0] _99;
    wire [4:0] _8;
    reg [4:0] _37;
    wire _101;
    wire _102;
    wire _9;
    wire _122;
    wire _123;
    wire [3:0] _28;
    wire _26;
    wire [3:0] _105;
    wire [3:0] _106;
    wire _104;
    wire [3:0] _108;
    wire [3:0] _10;
    reg [3:0] _27;
    wire _29;
    wire [4:0] _112;
    wire _110;
    wire [4:0] _113;
    wire [4:0] _12;
    reg [4:0] _20;
    wire _22;
    wire _121;
    wire _14;
    wire _23;
    wire _30;
    wire _124;
    wire _15;
    reg _34;
    wire _115;
    wire _114;
    wire _116;
    wire _120;
    assign _80 = 24'b000000000000000000000000;
    assign _77 = 5'b00000;
    assign _42 = 19'b0000000000000000000;
    assign _64 = 5'b00001;
    assign _63 = 5'b00010;
    always @* begin
        case (_37)
        0:
            _65 <= _64;
        1:
            _65 <= _63;
        2:
            _65 <= _63;
        3:
            _65 <= _63;
        default:
            _65 <= _64;
        endcase
    end
    assign _57 = 8'b00000000;
    always @(posedge clk) begin
        if (rst)
            _58 <= _57;
        else
            if (_14)
                _58 <= _55;
    end
    always @(posedge clk) begin
        if (rst)
            _55 <= _57;
        else
            if (_14)
                _55 <= _52;
    end
    always @(posedge clk) begin
        if (rst)
            _52 <= _57;
        else
            if (_14)
                _52 <= _49;
    end
    always @(posedge clk) begin
        if (rst)
            _49 <= _57;
        else
            if (_14)
                _49 <= _46;
    end
    always @(posedge clk) begin
        if (rst)
            _46 <= _57;
        else
            if (_14)
                _46 <= in_data;
    end
    always @* begin
        case (_37)
        0:
            _59 <= _46;
        1:
            _59 <= _49;
        2:
            _59 <= _52;
        3:
            _59 <= _55;
        default:
            _59 <= _58;
        endcase
    end
    assign _66 = $signed(_59) * $signed(_65);
    assign _67 = _66[12:12];
    assign _68 = { _67,
                   _67 };
    assign _69 = { _68,
                   _68 };
    assign _70 = { _69,
                   _68 };
    assign _71 = { _70,
                   _66 };
    assign _72 = _43 + _71;
    assign _38 = 5'b00101;
    assign _39 = _37 < _38;
    assign _40 = _34 & _39;
    assign _73 = _40 ? _72 : _43;
    assign _75 = _30 ? _42 : _73;
    assign _2 = _75;
    always @(posedge clk) begin
        if (rst)
            _43 <= _42;
        else
            _43 <= _2;
    end
    assign _76 = _43 + _71;
    assign _78 = { _76,
                   _77 };
    always @(posedge clk) begin
        if (rst)
            _81 <= _80;
        else
            if (_9)
                _81 <= _78;
    end
    assign _117 = 2'b01;
    assign _118 = _85 < _117;
    assign _86 = 2'b00;
    assign _93 = { gnd,
                   _7 };
    assign gnd = 1'b0;
    assign _91 = { gnd,
                   _9 };
    assign _92 = _85 + _91;
    assign _94 = _92 - _93;
    assign _6 = _94;
    always @(posedge clk) begin
        if (rst)
            _85 <= _86;
        else
            _85 <= _6;
    end
    assign _87 = _85 == _86;
    assign _88 = ~ _87;
    assign _82 = ~ rst;
    assign _89 = _82 & _88;
    assign _95 = _89 & out_ready;
    assign _7 = _95;
    assign _119 = _7 | _118;
    assign _32 = 1'b0;
    assign _100 = 5'b00100;
    assign vdd = 1'b1;
    assign _98 = _37 + _64;
    assign _99 = _34 ? _98 : _77;
    assign _8 = _99;
    always @(posedge clk) begin
        if (rst)
            _37 <= _77;
        else
            _37 <= _8;
    end
    assign _101 = _37 == _100;
    assign _102 = _34 & _101;
    assign _9 = _102;
    assign _122 = ~ _9;
    assign _123 = _34 & _122;
    assign _28 = 4'b0000;
    assign _26 = _14 & _22;
    assign _105 = 4'b0001;
    assign _106 = _27 - _105;
    assign _104 = _27 == _28;
    assign _108 = _104 ? _28 : _106;
    assign _10 = _108;
    always @(posedge clk) begin
        if (rst)
            _27 <= _28;
        else
            if (_26)
                _27 <= _10;
    end
    assign _29 = _27 == _28;
    assign _112 = _20 + _64;
    assign _110 = _20 == _100;
    assign _113 = _110 ? _20 : _112;
    assign _12 = _113;
    always @(posedge clk) begin
        if (rst)
            _20 <= _77;
        else
            if (_14)
                _20 <= _12;
    end
    assign _22 = _20 == _100;
    assign _121 = _120 & in_valid;
    assign _14 = _121;
    assign _23 = _14 & _22;
    assign _30 = _23 & _29;
    assign _124 = _30 | _123;
    assign _15 = _124;
    always @(posedge clk) begin
        if (rst)
            _34 <= _32;
        else
            _34 <= _15;
    end
    assign _115 = ~ _34;
    assign _114 = ~ rst;
    assign _116 = _114 & _115;
    assign _120 = _116 & _119;
    assign in_ready = _120;
    assign out_valid = _89;
    assign out_data = _81;

endmodule
