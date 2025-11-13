`timescale 1ns / 1ps

module Wallace_pipe_32_2stg(a,b,c,clk);
    
    input [15:0] a,b;
    input clk;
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
    
    reg [31:0] finalreg[0:1];
    always @(posedge clk) begin : onereg
        finalreg[0] <= stg7[0];
        finalreg[1] <= stg7[1];
    end
    
    assign c = finalreg[0] + finalreg[1];
endmodule
