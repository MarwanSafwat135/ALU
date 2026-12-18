// Sign Extension (5-bit Signed -> 8-bit Signed)
module sign_extend_5_to_8(res5, res5_ext);
    input  [4:0] res5;
    output [7:0] res5_ext;

    assign res5_ext = {res5[4], res5[4], res5[4], res5};
endmodule

// Signed 8-bit -> Sign + 7-bit Magnitude
module signed8_to_mag7(din, sign_neg, mag7);
    input  [7:0] din;
    output       sign_neg;
    output [6:0] mag7;

    wire [6:0] x;
    wire c0, c1, c2, c3, c4, c5, c6;

    assign sign_neg = din[7];
    assign x = din[6:0] ^ {7{sign_neg}};

    half_adder ha0(x[0], sign_neg, mag7[0], c0);
    half_adder ha1(x[1], c0,       mag7[1], c1);
    half_adder ha2(x[2], c1,       mag7[2], c2);
    half_adder ha3(x[3], c2,       mag7[3], c3);
    half_adder ha4(x[4], c3,       mag7[4], c4);
    half_adder ha5(x[5], c4,       mag7[5], c5);
    half_adder ha6(x[6], c5,       mag7[6], c6);
endmodule

// Add-3 Combinational Block
module add3_comb(in_val, out_val);
    input  [3:0] in_val;
    output [3:0] out_val;

    wire a3, a2, a1, a0;
    assign a3 = in_val[3];
    assign a2 = in_val[2];
    assign a1 = in_val[1];
    assign a0 = in_val[0];

    assign out_val[3] = a3 | (a2 & a1) | (a2 & a0);
    assign out_val[2] = (a2 & (~a1) & (~a0)) | (a3 & a0);
    assign out_val[1] = ((~a2) & a1) | (a1 & a0) | (a3 & (~a0));
    assign out_val[0] = (a3 & (~a0)) | ((~a3) & (~a2) & a0) | (a2 & a1 & (~a0));
endmodule

// Double Dabble for 7-bit Magnitude
module mag7_to_bcd(mag7, tens, ones);
    input  [6:0] mag7;
    output [2:0] tens;
    output [3:0] ones;

    wire [3:0] b0, b1, b2, b3;

    add3_comb u_add3_0({1'b0, mag7[6:4]}, b0);
    add3_comb u_add3_1({b0[2:0], mag7[3]}, b1);
    add3_comb u_add3_2({b1[2:0], mag7[2]}, b2);
    add3_comb u_add3_3({b2[2:0], mag7[1]}, b3);

    assign tens = {b1[3], b2[3], b3[3]};
    assign ones = {b3[2:0], mag7[0]};
endmodule

// 7-Segment Decoder (Active-Low)
module seven_segment(a, b, c, d, A, B, C, D, E, F, G);
    input  a, b, c, d;
    output A, B, C, D, E, F, G;

    assign A = ~(((~a)&((b&d)|c))|((a|(~d))&(~b)&(~c)));
    assign B = ~(((~a)&(c~^d))|((~b)&((~a)|(a&(~c)))));
    assign C = ~(((~a)&(b|d))|((a|(~d))&(~b)&(~c)));
    assign D = ~(((~a)&c&((~d)|(~b)))|((~b)&(~c)&(a|(~d)))|((~a)&b&(~c)&(d)));
    assign E = ~((~d)&(((~a)&c)|((~b)&(~c))));
    assign F = ~(((~a)&(~c)&(b|(~d)))|((~a)&b&(~d))|(a&(~b)&(~c)));
    assign G = ~(((~a)&c&((~d)|(~b)))|((~c)&(a^b)));
endmodule

// Display 1: Tens / Minus Sign / Blank
module tens_or_minus_7seg(tens, sign_neg, A, B, C, D, E, F, G);
    input  [2:0] tens;
    input        sign_neg;
    output       A, B, C, D, E, F, G;

    wire z, nz;
    wire rawA, rawB, rawC, rawD, rawE, rawF, rawG;

    assign z  = (~tens[2]) & (~tens[1]) & (~tens[0]);
    assign nz = ~z;

    seven_segment u_tens_dec(1'b0, tens[2], tens[1], tens[0], rawA, rawB, rawC, rawD, rawE, rawF, rawG);

    assign A = rawA | z;
    assign B = rawB | z;
    assign C = rawC | z;
    assign D = rawD | z;
    assign E = rawE | z;
    assign F = rawF | z;
    assign G = (nz & rawG) | (z & (~sign_neg));
endmodule

module alu_display_top(res5, res8, res4_low, sel_mul, clk, en, A1, B1, C1, D1, E1, F1, G1, A0, B0, C0, D0, E0, F0, G0);
    input  [4:0] res5;
    input  [7:0] res8;
    input  [3:0] res4_low;
    input        sel_mul;
    input        clk;
    input        en;
    output       A1, B1, C1, D1, E1, F1, G1;
    output       A0, B0, C0, D0, E0, F0, G0;

    wire [7:0] res5_ext;
    wire [3:0] upper_mux_out;
    wire [7:0] alu_out8;
    wire       sign_neg;
    wire [6:0] mag7;
    wire [2:0] tens;
    wire [3:0] ones;

    sign_extend_5_to_8 u_sext(res5, res5_ext);

    mux_2_1_4bit u_mux_hi (
        .a (res5_ext[7:4]),
        .b (res8[7:4]),
        .s (sel_mul),
        .f (upper_mux_out)
    );

    assign alu_out8 = {upper_mux_out, res4_low};

    signed8_to_mag7 u_s2m(alu_out8, sign_neg, mag7);
    mag7_to_bcd     u_dd(mag7, tens, ones);

    wire [3:0] register_segment0;
    wire [3:0] register_segment1;

    register_4bit r_segment0(.d(ones),             .clk(clk), .en(en), .q(register_segment0));
    register_4bit r_segment1(.d({tens, sign_neg}), .clk(clk), .en(en), .q(register_segment1));

    tens_or_minus_7seg u_disp1(register_segment1[3:1], register_segment1[0], A1, B1, C1, D1, E1, F1, G1);
    seven_segment      u_disp0(register_segment0[3], register_segment0[2], register_segment0[1], register_segment0[0], A0, B0, C0, D0, E0, F0, G0);
endmodule

// Third 7-segment display (Operation selector)
module show_op(input [1:0] op, output A2, B2, C2, D2, E2, F2, G2);
    seven_segment op_segment (
        .a(1'b0),
        .b(1'b0),
        .c(op[1]),
        .d(op[0]),
        .A(A2), .B(B2), .C(C2), .D(D2), .E(E2), .F(F2), .G(G2)
    );
endmodule

// Flags Register (Zero, Sign, Overflow/Carry)
module flags (input zeros, input sign, input carry, input clk, input en, output [2:0] LEDR);
    wire [3:0] register_flags;
    register_4bit r_flags(.d({1'b0, zeros, sign, carry}), .clk(clk), .en(en), .q(register_flags));
    assign LEDR[1] = register_flags[1];
    assign LEDR[2] = register_flags[2];
    assign LEDR[0] = register_flags[0];
endmodule
