// 1-bit full adder module
module full_adder (s, cout, a, b, c);
    input  a, b, c;
    output s, cout;
    wire   s1, c1, c2;

    xor G1 (s1, a, b);
    xor G2 (s, s1, c);
    and G4 (c1, a, b);
    and G5 (c2, s1, c);
    or  G3 (cout, c2, c1);
endmodule

// full 8-bit ripple carry adder module
module adder8 (a, b, cin, sum, cout);
    input  [7:0] a, b;
    input        cin;
    output [7:0] sum;
    output       cout;
    wire   c1, c2, c3, c4, c5, c6, c7;

    full_adder FA0 (sum[0], c1,   a[0], b[0], cin);
    full_adder FA1 (sum[1], c2,   a[1], b[1], c1);
    full_adder FA2 (sum[2], c3,   a[2], b[2], c2);
    full_adder FA3 (sum[3], c4,   a[3], b[3], c3);
    full_adder FA4 (sum[4], c5,   a[4], b[4], c4);
    full_adder FA5 (sum[5], c6,   a[5], b[5], c5);
    full_adder FA6 (sum[6], c7,   a[6], b[6], c6);
    full_adder FA7 (sum[7], cout, a[7], b[7], c7);
endmodule