`timescale 1ns/1ps

module testbench;

reg [3:0] a;
reg [3:0] b;
wire [4:0] sum;

adder uut (
    .a(a),
    .b(b),
    .sum(sum)
);

initial begin

    $dumpfile("adder.vcd");
    $dumpvars(0, testbench);

    a = 4'd0; b = 4'd0;
    #10;

    a = 4'd5; b = 4'd3;
    #10;

    a = 4'd10; b = 4'd7;
    #10;

    a = 4'd15; b = 4'd15;
    #10;

    $finish;

end

initial begin
    $monitor("Time=%0t  a=%d  b=%d  sum=%d", $time, a, b, sum);
end

endmodule