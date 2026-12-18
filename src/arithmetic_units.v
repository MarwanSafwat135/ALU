// Arithmetic Units (Add / Sub / Move & Signed 4x4 Baugh-Wooley Multiplier)
module add_sub_move_unit (
    input        sub,
    input        not_move,
    input  [3:0] a, b,
    output [3:0] sum,
    output       cout
);
    wire [3:0] b_final = (b & {4{not_move}}) ^ {4{sub}};
    four_bit_adder u_add (.a(a), .b(b_final), .cin(sub), .sum(sum), .cout(cout));
endmodule

// Signed 4x4 Multiplier
module multiplier_4x4 (
    input  [3:0] a, b,
    output [7:0] product
);
    wire [3:0] s1, s2;
    wire       c1, c2, c7;

    assign product[0] = a[0] & b[0];

    four_bit_adder m1 (
        .cin(1'b0),
        .a({1'b1, ~(a[3] & b[0]), a[2] & b[0], a[1] & b[0]}),
        .b({~(a[3] & b[1]), a[2] & b[1], a[1] & b[1], a[0] & b[1]}),
        .sum({s1[2], s1[1], s1[0], product[1]}),
        .cout(c1)
    );

    four_bit_adder m2 (
        .cin(1'b0),
        .a({c1, s1[2], s1[1], s1[0]}),
        .b({~(a[3] & b[2]), a[2] & b[2], a[1] & b[2], a[0] & b[2]}),
        .sum({s2[2], s2[1], s2[0], product[2]}),
        .cout(c2)
    );

    four_bit_adder m3 (
        .cin(1'b0),
        .a({c2, s2[2], s2[1], s2[0]}),
        .b({a[3] & b[3], ~(a[2] & b[3]), ~(a[1] & b[3]), ~(a[0] & b[3])}),
        .sum(product[6:3]),
        .cout(c7)
    );

    assign product[7] = ~c7;
endmodule
