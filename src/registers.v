// Edge-Triggered D Flip-Flop (6-NAND implementation)
module d_flip_flop (
    input  d, clk,
    output q
);
    wire A, S, R, B, q_int, q_bar;
    wire d_bar;

    assign d_bar = ~d;

    assign A = ~(B & S);
    assign S = ~(A & clk);

    assign R = ~(S & clk & B);
    assign B = ~(R & d_bar);

    assign q_int = ~(S & q_bar);
    assign q_bar = ~(q_int & R);

    assign q = q_bar;
endmodule

module register_4bit (
    input  [3:0] d,
    input        clk, en,
    output [3:0] q
);
    wire [3:0] d_next;

    mux_2_1_4bit en_mux (
        .a(q),
        .b(d),
        .s(en),
        .f(d_next)
    );

    d_flip_flop ff0 (.d(d_next[0]), .clk(clk), .q(q[0]));
    d_flip_flop ff1 (.d(d_next[1]), .clk(clk), .q(q[1]));
    d_flip_flop ff2 (.d(d_next[2]), .clk(clk), .q(q[2]));
    d_flip_flop ff3 (.d(d_next[3]), .clk(clk), .q(q[3]));
endmodule
