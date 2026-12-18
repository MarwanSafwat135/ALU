// Multiplexers & Decoder
module mux_2_1 (
    input  a, b, s,
    output f
);
    // s = 0 -> a | s = 1 -> b
    assign f = (a & ~s) | (b & s);
endmodule

module mux_2_1_4bit (
    input  [3:0] a, b,
    input        s,
    output [3:0] f
);
    mux_2_1 m0 (.a(a[0]), .b(b[0]), .s(s), .f(f[0]));
    mux_2_1 m1 (.a(a[1]), .b(b[1]), .s(s), .f(f[1]));
    mux_2_1 m2 (.a(a[2]), .b(b[2]), .s(s), .f(f[2]));
    mux_2_1 m3 (.a(a[3]), .b(b[3]), .s(s), .f(f[3]));
endmodule

module mux_4_1 (
    input  in0, in1, in2, in3,
    input  s0, s1,
    output f
);
    wire w0, w1;

    mux_2_1 m1 (.a(in0), .b(in1), .s(s0), .f(w0));
    mux_2_1 m2 (.a(in2), .b(in3), .s(s0), .f(w1));
    mux_2_1 m3 (.a(w0),  .b(w1),  .s(s1), .f(f));
endmodule

module mux_4_1_4bit (
    input  [3:0] in0, in1, in2, in3,
    input  [1:0] sel,
    output [3:0] f
);
    mux_4_1 m0 (.in0(in0[0]), .in1(in1[0]), .in2(in2[0]), .in3(in3[0]), .s0(sel[0]), .s1(sel[1]), .f(f[0]));
    mux_4_1 m1 (.in0(in0[1]), .in1(in1[1]), .in2(in2[1]), .in3(in3[1]), .s0(sel[0]), .s1(sel[1]), .f(f[1]));
    mux_4_1 m2 (.in0(in0[2]), .in1(in1[2]), .in2(in2[2]), .in3(in3[2]), .s0(sel[0]), .s1(sel[1]), .f(f[2]));
    mux_4_1 m3 (.in0(in0[3]), .in1(in1[3]), .in2(in2[3]), .in3(in3[3]), .s0(sel[0]), .s1(sel[1]), .f(f[3]));
endmodule

module decoder_2_4 (
    input  [1:0] sel,
    output       y0, y1, y2, y3
);
    assign y0 = ~sel[1] & ~sel[0]; // 00 -> Register 0
    assign y1 = ~sel[1] &  sel[0]; // 01 -> Register 1
    assign y2 =  sel[1] & ~sel[0]; // 10 -> Register 2
    assign y3 =  sel[1] &  sel[0]; // 11 -> Not Used
endmodule
