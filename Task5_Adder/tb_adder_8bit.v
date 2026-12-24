// testbench module
module addertest;
    reg [7:0] a, b;
    reg cin;
    wire [7:0] sum;
    wire cout;
    integer i;

    adder8 DUT (a, b, cin, sum, cout);

    initial
    begin
        $dumpfile("adder8.vcd"); $dumpvars(0, addertest);
        $monitor($time, " a=%d, b=%d, cin=%b, sum=%d, cout=%b", a, b, cin, sum, cout);

        // some test cases
        #5 a = 8'd0;   b = 8'd0;   cin = 1'b0; // 0 + 0
        #5 a = 8'd255; b = 8'd1;   cin = 1'b0; // 255 + 1
        #5 a = 8'd255; b = 8'd0;   cin = 1'b1; // 255 + 0 + carry-in
        #5 a = 8'hAA;  b = 8'h55;  cin = 1'b1; // 170 + 85 + carry-in

        // Random test cases
        for (i = 0; i < 8; i = i + 1) begin
            #5 a = $random; b = $random; cin = $random;
        end

        #5 $finish;
    end
endmodule