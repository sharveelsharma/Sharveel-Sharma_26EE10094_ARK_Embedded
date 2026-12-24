`timescale 1ns/1ps

module tb_traffic_light_fsm;

    reg        clk;
    reg        reset;
    wire [2:0] main;
    wire [2:0] side;
    wire [1:0] state_out;
    wire [3:0] timer_out;

    // Instantiate the Unit Under Test (UUT)
    traffic_light_fsm #(
        .GREEN_CYCLES(5),
        .YELLOW_CYCLES(2)
    ) uut (
        .clk(clk),
        .reset(reset),
        .main(main),
        .side(side),
        .state_out(state_out),
        .timer_out(timer_out)
    );

    // 10ns clock period (5ns high, 5ns low)
    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        // Setup waveform dump for GTKWave
        $dumpfile("traffic_light.vcd");
        $dumpvars(0, tb_traffic_light_fsm);

        // Print status in console for quick verification
        $display("Time(ns) | rst | state | timer | main(RYG) | side(RYG)");
        $monitor("%8t |  %b  |   %b  |  %2d   |    %b    |    %b",
                 $time, reset, state_out, timer_out, main, side);

        // Apply active-high reset for 2 clock cycles
        reset = 1;
        repeat (2) @(posedge clk);
        reset = 0;

        // Run for 32 clock cycles (> 2 full cycles of 14 cycles each)
        repeat (32) @(posedge clk);

        $finish;
    end

endmodule