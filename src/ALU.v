// Top-Level 4-bit Signed ALU
module ALU (
    input  [9:0] sw,
    input        clk,
    output       A2, B2, C2, D2, E2, F2, G2,
    output       A1, B1, C1, D1, E1, F1, G1,
    output       A0, B0, C0, D0, E0, F0, G0,
    output [2:0] LEDR
);
    wire [3:0] result;
    wire [3:0] r0_out, r1_out, r2_out;
    wire [1:0] op_sel   = sw[1:0]; // 00:Add, 01:Sub, 10:Mult, 11:Move
    wire [1:0] op1_sel  = sw[3:2]; // 00:R0,  01:R1,  10:R2,   11:IMM
    wire [1:0] op2_sel  = sw[5:4]; // 00:R0,  01:R1,  10:R2,   11:Unused
    wire [3:0] imm_val  = sw[9:6];

    wire not_move = ~op_sel[1];
    wire is_sub   = ~op_sel[1] &  op_sel[0]; // 01
    wire is_mult  =  op_sel[1] & ~op_sel[0]; // 10

    wire [3:0] op_a, op_b;
    wire [3:0] add_sub_move_res;
    wire       add_cout;
    wire [7:0] mult_product;

    wire en_r0, en_r1, en_r2, unused_en;

    mux_4_1_4bit mux_op_a (
        .in0(r0_out), .in1(r1_out), .in2(r2_out), .in3(imm_val),
        .sel(op1_sel),
        .f(op_a)
    );

    mux_4_1_4bit mux_op_b (
        .in0(r0_out), .in1(r1_out), .in2(r2_out), .in3({3'b000, is_mult}),
        .sel(op2_sel),
        .f(op_b)
    );

    add_sub_move_unit u_add_sub_move (
        .sub(is_sub),
        .not_move(not_move),
        .a(op_a),
        .b(op_b),
        .sum(add_sub_move_res),
        .cout(add_cout)
    );

    multiplier_4x4 u_mult (
        .a(op_a),
        .b(op_b),
        .product(mult_product)
    );

    wire b3_eff   = (op_b[3] & not_move) ^ is_sub;
    wire res5_msb = (not_move & (op_a[3] ^ b3_eff ^ add_cout)) | ((~not_move) & op_a[3]);

    mux_2_1_4bit mux_result (
        .a(add_sub_move_res),
        .b(mult_product[3:0]),
        .s(is_mult),
        .f(result)
    );

    decoder_2_4 dest_dec (
        .sel(op2_sel),
        .y0(en_r0),
        .y1(en_r1),
        .y2(en_r2),
        .y3(unused_en)
    );

    register_4bit reg0 (.d(result), .clk(clk), .en(en_r0), .q(r0_out));
    register_4bit reg1 (.d(result), .clk(clk), .en(en_r1), .q(r1_out));
    register_4bit reg2 (.d(result), .clk(clk), .en(en_r2), .q(r2_out));

    alu_display_top u_display (
        .res5     ({res5_msb, add_sub_move_res}),
        .res8     (mult_product),
        .res4_low (result),
        .sel_mul  (is_mult),
        .clk      (clk),
        .en       (~unused_en),
        .A1(A1), .B1(B1), .C1(C1), .D1(D1), .E1(E1), .F1(F1), .G1(G1),
        .A0(A0), .B0(B0), .C0(C0), .D0(D0), .E0(E0), .F0(F0), .G0(G0)
    );

    show_op show (
        .op(op_sel),
        .A2(A2), .B2(B2), .C2(C2), .D2(D2), .E2(E2), .F2(F2), .G2(G2)
    );

    wire [3:0] upper_4bits;
    mux_2_1_4bit u_mux_hi (
        .a({4{res5_msb}}),
        .b(mult_product[7:4]),
        .s(is_mult),
        .f(upper_4bits)
    );

    wire is_move      = op_sel[1] & op_sel[0]; // 11: Move
    wire overflow     = |(upper_4bits ^ {4{result[3]}});
    wire carry_result = (~is_move) & overflow;
    wire is_zero      = (is_mult & (~|mult_product)) | ((~is_mult) & (~|{res5_msb, add_sub_move_res}));

    flags f1(
        .zeros(is_zero),
        .sign(upper_4bits[3]),
        .carry(carry_result),
        .clk(clk),
        .en(~unused_en),
        .LEDR(LEDR)
    );
endmodule