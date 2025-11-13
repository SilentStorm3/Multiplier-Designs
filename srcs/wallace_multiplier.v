`timescale 1 ns / 1 ps

module fa(a,b,cin,s,cout);
    input a,b,cin;
    output s,cout;
    
    assign s = a ^ b ^ cin;
    assign cout = ((a ^ b) & cin) | (a & b);
endmodule

module fa32(x,y,z,s,c);
    input [31:0] x,y,z;
    output [31:0] s,c;
    
    wire [31:0] tc;
    genvar i;
    generate
        for (i = 0; i < 32; i = i+1) begin : comp3_2
            fa fa_inst(x[i], y[i], z[i], s[i], tc[i]);
        end 
    endgenerate
    assign c = {tc[30:0], 1'b0};
endmodule

module CPA32(x,y,s);
    input [31:0] x,y;
    output [31:0] s;
    
    wire [31:0] temp, c;
    
    ha ha_inst_CPA(x[0], y[0], temp[0], c[0]);
    genvar i;
    generate 
        for (i = 1; i < 32; i = i+1) begin : CPA32bit
            fa fa_inst(x[i], y[i], c[i-1], temp[i], c[i]);
        end
    endgenerate
    
    assign s = temp;
endmodule

module Wallace(a,b,c);

    input [15:0] a,b;
    output [31:0] c;
    
    wire [31:0] stg1[0:15];
    
    genvar i, j;
    generate 
        for (i = 0; i < 16; i = i+1) begin : PProw
            for (j = 0; j < 32; j = j+1) begin : PPcol
                if ((j < i) | (j >= i + 16))
                    assign stg1[i][j] = 0;
                else 
                    assign stg1[i][j] = b[i] & a[j-i];
            end
        end
    endgenerate 
    
    wire [31:0] stg2[0:10];
    
    generate
        for (i = 0; i < 5; i = i+1) begin : stg1_2
            fa32 fa32_inst(stg1[3*i], stg1[3*i+1], stg1[3*i+2], stg2[2*i], stg2[2*i+1]);
        end
    endgenerate
    assign stg2[10] = stg1[15];
    
    wire [31:0] stg3[0:7];
    
    generate
        for (i = 0; i < 3; i = i+1) begin : stg2_3
            fa32 fa32_inst(stg2[3*i], stg2[3*i+1], stg2[3*i+2], stg3[2*i], stg3[2*i+1]);
        end
    endgenerate
    assign stg3[6] = stg2[9];
    assign stg3[7] = stg2[10];
    
    wire [31:0] stg4[0:5];
    
    generate
        for (i = 0; i < 2; i = i+1) begin : stg3_4
            fa32 fa32_inst(stg3[3*i], stg3[3*i+1], stg3[3*i+2], stg4[2*i], stg4[2*i+1]);
        end
    endgenerate 
    assign stg4[4] = stg3[6];
    assign stg4[5] = stg3[7];
    
    wire [31:0] stg5[0:3];
    
    generate
        for (i = 0; i < 2; i = i+1) begin : stg4_5
            fa32 fa32_inst(stg4[3*i], stg4[3*i+1], stg4[3*i+2], stg5[2*i], stg5[2*i+1]);
        end
    endgenerate
    
    wire[31:0] stg6[0:2];
 
    fa32 fa32_inst_stg5_6(stg5[0], stg5[1], stg5[2], stg6[0], stg6[1]);
    assign stg6[2] = stg5[3];
    
    wire [31:0] stg7[0:1];
    
    fa32 fa32_inst_stg6_7(stg6[0], stg6[1], stg6[2], stg7[0], stg7[1]);
    
//    wire [31:0] finalResult;
    
//    CPA32 CPA32_finalsum(stg7[0], stg7[1], finalResult);
    
    assign c = stg7[0] + stg7[1];
endmodule

//module comp43(a,b,c,d,s,c1,c2);
//    input a,b,c,d;
//    output s,c1,c2;
    
//    wire s1,ic1,s2,ic2,ic3;
    
//    ha ha1(a,b,s1,ic1);
//    ha ha2(c,d,s2,ic2);
//    ha ha3(s1,s2,s,ic3);
//    fa fa1(ic1,ic2,ic3,c1,c2);
//endmodule