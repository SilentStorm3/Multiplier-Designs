`timescale 1ns / 1ps

module multtb_wallace;
reg clk = 0;
always #5 clk = ~clk;
reg [15:0] a, b;
wire [31:0] c;

Wallace_73_pipe uut (
    .a(a),
    .b(b),
    .c(c),
    .clk(clk)
);

integer i;

initial begin
//    $dumpfile("wave.vcd");
//    $dumpvars(0, multtb_wallace);
    
    for (i = 0; i < 100; i = i + 1) begin
        a = i;
        b = i;
        #10;
    end
    
    $finish;
end

endmodule
