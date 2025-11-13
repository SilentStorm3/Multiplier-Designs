`timescale 1ns / 1ps

module comp73(a,b,c,d,e,f,g, s,c1,c2);
    input a,b,c,d,e,f,g;
    output s,c1,c2;
    
    wire t1,t2,t3,t4,t5;
    fa fa_inst1(a,b,c,t1,t2);
    fa fa_inst2(d,e,f,t3,t4);
    fa fa_inst3(t1,t3,g,s,t5);
    fa fa_inst4(t2,t4,t5,c1,c2);
endmodule

module comp73_32(a,b,c,d,e,f,g, s,c1,c2); 
    
    input [31:0] a,b,c,d,e,f,g;
    output [31:0] s,c1,c2;
    
    wire [31:0] temp1, temp2;
    genvar k;
    generate 
        for (k = 0; k < 32; k = k+1) begin : comp73_loop
            comp73 comp73_inst(a[k],b[k],c[k],d[k],e[k],f[k],g[k],s[k],temp1[k],temp2[k]);
        end
    endgenerate
    assign c1 = {temp1, 1'b0};
    assign c2 = {temp2, 2'b0};
endmodule

module Wallace_73_pipe(a,b,c,clk);

    input [31:0] a,b;
    input clk;
    output [31:0] c;
    
    wire [31:0] stg1w[0:15];
    
    genvar i, j;
    generate 
        for (i = 0; i < 16; i = i+1) begin : PProw
            for (j = 0; j < 32; j = j+1) begin : PPcol
                if ((j < i) | (j >= i + 16))
                    assign stg1w[i][j] = 0;
                else 
                    assign stg1w[i][j] = b[i] & a[j-i];
            end
        end
    endgenerate 
    
    reg [31:0] stg1r[0:15];
    always @(posedge clk) begin : stg1_2
        integer k;
        for (k = 0; k < 16; k = k+1) begin 
            stg1r[k] <= stg1w[k];
        end
    end
    
    wire [31:0] stg2w[0:7];
    
    comp73_32 comp73_32_inst1(stg1r[0],stg1r[1],stg1r[2],stg1r[3],
    stg1r[4],stg1r[5],stg1r[6],stg2w[0],stg2w[1],stg2w[2]);
    comp73_32 comp73_32_inst2(stg1r[7],stg1r[8],stg1r[9],stg1r[10],
    stg1r[11],stg1r[12],stg1r[13],stg2w[3],stg2w[4],stg2w[5]);
    assign stg2w[6] = stg1r[14];
    assign stg2w[7] = stg1r[15];
    
    reg [31:0] stg2r[0:7];
    always @(posedge clk) begin : stg2_3
        integer k;
        for (k = 0; k < 8; k = k+1) begin 
            stg2r[k] <= stg2w[k];
        end
    end
    
    wire [31:0] stg3w[0:3];
    
    comp73_32 comp73_32_inst3(stg2r[0],stg2r[1],stg2r[2],stg2r[3],
    stg2r[4],stg2r[5],stg2r[6],stg3w[0],stg3w[1],stg3w[2]);
    assign stg3w[3] = stg2r[7];
    
    reg [31:0] stg3r[0:3];
    always @(posedge clk) begin : stg3_4
        integer k;
        for (k = 0; k < 4; k = k+1) begin 
            stg3r[k] <= stg3w[k];
        end
    end
    
    wire [31:0] stg4w[0:1];
    wire [31:0] temp[0:1];
    
    fa32 fa32_inst1(stg3r[0],stg3r[1],stg3r[2], temp[0],temp[1]);
    fa32 fa32_inst2(stg3r[3],temp[0],temp[1], stg4w[0],stg4w[1]);
    
    reg [31:0] stg4r[0:1];
    always @(posedge clk) begin : stg4_5
        integer k;
        for (k = 0; k < 2; k = k+1) begin 
            stg4r[k] <= stg4w[k];
        end
    end
    
    wire [31:0] final;
    assign final = stg4r[0] + stg4r[1];
    
    reg [31:0] finalr;
    always @(posedge clk) begin : final_stg
        finalr <= final;
    end
    
    assign c = finalr;
endmodule
