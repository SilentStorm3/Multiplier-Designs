`timescale 1 ns / 1 ps

module ha(a,b,s,c);
    input a,b;
    output s,c;

    assign s = a ^ b;
    assign c = a & b;

endmodule

module array_multiplier(a,b,c);
    input [15:0] a,b;
    output [31:0] c;
    
    wire [16:0] sum [0:16];
    wire [16:0] carry [0:16];
    
    genvar i, j;
    generate
        for (i = 0; i < 16; i = i + 1) begin
            assign sum[0][i] = 0;
            assign carry[0][i] = 0;
            assign carry[i][16] = 0;
            assign sum[i][16] = 0;
        end
    endgenerate
    generate
        for (i = 1; i <= 16; i = i + 1) begin: row_loop
            ha inst1(a[0] & b[i-1], sum[i-1][1], sum[i][0], carry[i][0]);
            for (j = 1; j < 16; j = j + 1) begin: col_loop
                fa inst2(a[j] & b[i-1], sum[i-1][j+1], carry[i][j-1], sum[i][j], carry[i][j]);
            end
        end
    endgenerate
    assign c[0] = sum[1][0];
    
    generate
        for (i = 1; i < 16; i = i + 1) begin
            assign c[i] = sum[i+1][0];
            assign c[16+i-1] = sum[16][i];
        end
    endgenerate
    assign c[31] = carry[16][15];
endmodule


//module array_multiplier(a,b,c);
//    input [1:0] a,b;
//    output [3:0] c;
    
//    wire [2:0] sum [0:2];
//    wire [2:0] carry [0:2];
    
//    genvar i, j;
//    generate
//        for (i = 0; i <= 2; i = i + 1) begin
//            assign sum[0][i] = 0;
//            assign carry[0][i] = 0;
//            assign carry[i][2] = 0;
//            assign sum[i][2] = 0;
//        end
//    endgenerate
//    generate
//        for (i = 1; i <= 2; i = i + 1) begin: row_loop
//            ha inst1(a[0] & b[i-1], sum[i-1][1], sum[i][0], carry[i][0]);
//            for (j = 1; j < 2; j = j + 1) begin: col_loop
//                fa inst2(a[j] & b[i-1], sum[i-1][j+1], carry[i][j-1], sum[i][j], carry[i][j]);
//            end
//        end
//    endgenerate
//    assign c[0] = sum[1][0];
    
//    generate
//        for (i = 1; i < 2; i = i + 1) begin
//            assign c[i] = sum[i+1][0];
//            assign c[2+i-1] = sum[2][i];
//        end
//    endgenerate
//    assign c[3] = carry[2][1];
//endmodule
