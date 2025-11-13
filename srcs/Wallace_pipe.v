`timescale 1 ns / 1 ps

module Wallace_pipe_32(a,b,c,clk);

    input [15:0] a,b;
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
    always @(posedge clk) begin : stg1_assign
        integer k;
        for (k = 0; k < 16; k = k+1) begin
            stg1r[k] <= stg1w[k];
        end
    end
    
    wire [31:0] stg2w[0:10];
    
    generate
        for (i = 0; i < 5; i = i+1) begin : stg1_2
            fa32 fa32_inst(stg1r[3*i], stg1r[3*i+1], stg1r[3*i+2], stg2w[2*i], stg2w[2*i+1]);
        end
    endgenerate
    assign stg2w[10] = stg1r[15];
    
    reg [31:0] stg2r[0:10];
    always @(posedge clk) begin : stg2_assign
        integer k;
        for (k = 0; k < 11; k = k+1) begin
            stg2r[k] <= stg2w[k];
        end
    end
    
    wire [31:0] stg3w[0:7];
    
    generate
        for (i = 0; i < 3; i = i+1) begin : stg2_3
            fa32 fa32_inst(stg2r[3*i], stg2r[3*i+1], stg2r[3*i+2], stg3w[2*i], stg3w[2*i+1]);
        end
    endgenerate
    assign stg3w[6] = stg2r[9];
    assign stg3w[7] = stg2r[10];
    
    reg [31:0] stg3r[0:7];
    always @(posedge clk) begin : stg3_assign
        integer k;
        for (k = 0; k < 8; k = k+1) begin
            stg3r[k] <= stg3w[k];
        end
    end
    
    wire [31:0] stg4w[0:5];
    
    generate
        for (i = 0; i < 2; i = i+1) begin : stg3_4
            fa32 fa32_inst(stg3r[3*i], stg3r[3*i+1], stg3r[3*i+2], stg4w[2*i], stg4w[2*i+1]);
        end
    endgenerate 
    assign stg4w[4] = stg3r[6];
    assign stg4w[5] = stg3r[7];
    
    reg [31:0] stg4r[0:5];
    always @(posedge clk) begin : stg4_assign
        integer k;
        for (k = 0; k < 6; k = k+1) begin
            stg4r[k] <= stg4w[k];
        end
    end
    
    wire [31:0] stg5w[0:3];
    
    generate
        for (i = 0; i < 2; i = i+1) begin : stg4_5
            fa32 fa32_inst(stg4r[3*i], stg4r[3*i+1], stg4r[3*i+2], stg5w[2*i], stg5w[2*i+1]);
        end
    endgenerate
    
    reg [31:0] stg5r[0:3];
    always @(posedge clk) begin : stg5_assign
        integer k;
        for (k = 0; k < 4; k = k+1) begin
            stg5r[k] <= stg5w[k];
        end
    end
    
    wire[31:0] stg6w[0:2];
 
    fa32 fa32_inst_stg5_6(stg5r[0], stg5r[1], stg5r[2], stg6w[0], stg6w[1]);
    assign stg6w[2] = stg5r[3];
    
    reg [31:0] stg6r[0:2];
    always @(posedge clk) begin : stg6_assign
        integer k;
        for (k = 0; k < 3; k = k+1) begin
            stg6r[k] <= stg6w[k];
        end
    end
    
    wire [31:0] stg7w[0:1];
    
    fa32 fa32_inst_stg6_7(stg6r[0], stg6r[1], stg6r[2], stg7w[0], stg7w[1]);

    
    reg [31:0] stg7r[0:1];
    always @(posedge clk) begin : stg7_assign
        stg7r[0] <= stg7w[0];
        stg7r[1] <= stg7w[1];
    end
    
    assign c = stg7r[0] + stg7r[1];
endmodule
