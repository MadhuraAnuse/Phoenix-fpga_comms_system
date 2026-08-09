`timescale 1ns / 1ps

module packet_sender
(
    input  wire        clk,
    input  wire        rst,

    input  wire        start,
    input  wire [15:0] packet_in,

    input  wire        tx_busy,

    output reg         tx_start,
    output reg  [7:0]  tx_data,

    output reg         done
);

    // One-hot FSM
    localparam IDLE       = 6'b000001;
    localparam START_HIGH = 6'b000010;
    localparam WAIT_HIGH  = 6'b000100;
    localparam START_LOW  = 6'b001000;
    localparam WAIT_LOW   = 6'b010000;
    localparam FINISH     = 6'b100000;

    reg [5:0] state;

    always @(posedge clk)
    begin

        if (rst)
        begin
            state    <= IDLE;
            tx_start <= 1'b0;
            tx_data  <= 8'h00;
            done     <= 1'b0;
        end

        else
        begin

            tx_start <= 1'b0;
            done     <= 1'b0;

            case (state)

                IDLE:
                begin
                    if (start)
                    begin
                        state <= START_HIGH;
                    end
                end

                START_HIGH:
                begin
                    tx_data  <= packet_in[15:8];
                    tx_start <= 1'b1;
                    state    <= WAIT_HIGH;
                end

                // Wait for UART TX to actually start
                WAIT_HIGH:
                begin
                    if (tx_busy)
                    begin
                        state <= START_LOW;
                    end
                end

                // Wait for first byte to finish,
                // then launch second byte
                START_LOW:
                begin
                    if (!tx_busy)
                    begin
                        tx_data  <= packet_in[7:0];
                        tx_start <= 1'b1;
                        state    <= WAIT_LOW;
                    end
                end

                // Wait for second byte to start
                WAIT_LOW:
                begin
                    if (tx_busy)
                    begin
                        state <= FINISH;
                    end
                end

                // Wait for second byte to finish
                FINISH:
                begin
                    if (!tx_busy)
                    begin
                        done  <= 1'b1;
                        state <= IDLE;
                    end
                end

                default:
                begin
                    state <= IDLE;
                end

            endcase

        end

    end

endmodule