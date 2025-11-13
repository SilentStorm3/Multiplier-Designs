module kogge_stone_32 (
    input  wire [31:0] a,
    input  wire [31:0] b,
    input  wire        cin,
    output wire [31:0] sum,
    output wire        cout
);
    wire [31:0] p0 = a ^ b;
    wire [31:0] g0 = a & b;

    wire [31:0] p1, g1;
    genvar i;
    generate
        for (i = 0; i < 32; i = i+1) begin : s1
            assign p1[i] = (i >= 1) ? (p0[i] & p0[i-1])        : p0[i];
            assign g1[i] = (i >= 1) ? (g0[i] | (p0[i] & g0[i-1])) : g0[i];
        end
    endgenerate

    wire [31:0] p2, g2;
    generate
        for (i = 0; i < 32; i = i+1) begin : s2
            assign p2[i] = (i >= 2) ? (p1[i] & p1[i-2])          : p1[i];
            assign g2[i] = (i >= 2) ? (g1[i] | (p1[i] & g1[i-2])) : g1[i];
        end
    endgenerate
    
    wire [31:0] p3, g3;
    generate
        for (i = 0; i < 32; i = i+1) begin : s3
            assign p3[i] = (i >= 4) ? (p2[i] & p2[i-4])          : p2[i];
            assign g3[i] = (i >= 4) ? (g2[i] | (p2[i] & g2[i-4])) : g2[i];
        end
    endgenerate

    wire [31:0] p4, g4;
    generate
        for (i = 0; i < 32; i = i+1) begin : s4
            assign p4[i] = (i >= 8) ? (p3[i] & p3[i-8])          : p3[i];
            assign g4[i] = (i >= 8) ? (g3[i] | (p3[i] & g3[i-8])) : g3[i];
        end
    endgenerate

    wire [31:0] p5, g5;
    generate
        for (i = 0; i < 32; i = i+1) begin : s5
            assign p5[i] = (i >= 16) ? (p4[i] & p4[i-16])           : p4[i];
            assign g5[i] = (i >= 16) ? (g4[i] | (p4[i] & g4[i-16])) : g4[i];
        end
    endgenerate

    wire [31:0] c;
    assign c[0] = cin;
    generate
        for (i = 1; i < 32; i = i+1) begin : carries
            assign c[i] = g5[i-1] | (p5[i-1] & cin);
        end
    endgenerate

    assign sum  = p0 ^ c;
    assign cout = g5[31] | (p5[31] & cin);
endmodule