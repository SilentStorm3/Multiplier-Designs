`timescale 1ns / 1ns

module mult_tb;

reg [15:0] a, b;
wire [31:0] c;

array_multiplier uut (
    .a(a),
    .b(b),
    .c(c)
);

integer i;

initial begin
    $dumpfile("wave.vcd");
    $dumpvars(0, mult_tb);
    
    for (i = 0; i < 100; i = i + 1) begin
        a = $random;
        b = $random;
        #10;
    end
    
    $finish;
end

endmodule
