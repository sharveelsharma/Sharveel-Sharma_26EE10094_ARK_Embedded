`timescale 1ns/1ps

module traffic_light_fsm #(
    parameter GREEN_CYCLES  = 5, // Scaled-down count for simulation
    parameter YELLOW_CYCLES = 2
)(
    input  wire       clk,
    input  wire       reset,      // Active-high reset
    output reg  [2:0] main,       // {Red, Yellow, Green}
    output reg  [2:0] side,       // {Red, Yellow, Green}
    output reg  [1:0] state_out,  // Exposed for easy waveform viewing
    output reg  [3:0] timer_out   // Exposed for easy waveform viewing
);

    // State encodings
    localparam [1:0] S0_MAIN_GREEN  = 2'b00,
                     S1_MAIN_YELLOW = 2'b01,
                     S2_SIDE_GREEN  = 2'b10,
                     S3_SIDE_YELLOW = 2'b11;

    // Light encodings: {Red, Yellow, Green}
    localparam [2:0] RED    = 3'b100,
                     YELLOW = 3'b010,
                     GREEN  = 3'b001;

    reg [1:0] state, next_state;
    reg [3:0] timer;

    // 1. Sequential Block: State Register & Counter-Based Timer
    always @(posedge clk) begin
        if (reset) begin
            state <= S0_MAIN_GREEN;
            timer <= 4'd0;
        end else if (state != next_state) begin
            state <= next_state;
            timer <= 4'd0; // Reset timer on state transition
        end else begin
            state <= state;
            timer <= timer + 4'd1; // Increment timer while in same state
        end
    end

    // 2. Combinational Block: Next-State Logic
    always @(*) begin
        next_state = state;
        case (state)
            S0_MAIN_GREEN: begin
                if (timer == GREEN_CYCLES - 1)
                    next_state = S1_MAIN_YELLOW;
            end
            S1_MAIN_YELLOW: begin
                if (timer == YELLOW_CYCLES - 1)
                    next_state = S2_SIDE_GREEN;
            end
            S2_SIDE_GREEN: begin
                if (timer == GREEN_CYCLES - 1)
                    next_state = S3_SIDE_YELLOW;
            end
            S3_SIDE_YELLOW: begin
                if (timer == YELLOW_CYCLES - 1)
                    next_state = S0_MAIN_GREEN;
            end
            default: next_state = S0_MAIN_GREEN;
        endcase
    end

    // 3. Combinational Block: Moore Output Logic
    // Outputs depend ONLY on current state (never simultaneously green)
    always @(*) begin
        case (state)
            S0_MAIN_GREEN: begin
                main = GREEN;
                side = RED;
            end
            S1_MAIN_YELLOW: begin
                main = YELLOW;
                side = RED;
            end
            S2_SIDE_GREEN: begin
                main = RED;
                side = GREEN;
            end
            S3_SIDE_YELLOW: begin
                main = RED;
                side = YELLOW;
            end
            default: begin
                main = GREEN;
                side = RED;
            end
        endcase

        // Expose internal signals for debugging/waveform deliverables
        state_out = state;
        timer_out = timer;
    end

endmodule