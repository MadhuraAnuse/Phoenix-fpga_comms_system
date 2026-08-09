`timescale 1ns / 1ps

module packet_receiver
(
    input  wire        clk,
    input  wire        rst,

    input  wire [7:0]  rx_data,
    input  wire        rx_done,

    output reg  [15:0] packet_out,
    output reg         packet_valid
);

    localparam IDLE      = 2'b00;
    localparam WAIT_LOW  = 2'b01;

    reg [1:0] state;

    always @(posedge clk)
    begin

        if (rst)
        begin
            state        <= IDLE;
            packet_out   <= 16'd0;
            packet_valid <= 1'b0;
        end

        else
        begin

            packet_valid <= 1'b0;

            case (state)

                //----------------------------------
                // Wait for first byte
                //----------------------------------

                IDLE:
                begin
                    if (rx_done)
                    begin
                        packet_out[15:8] <= rx_data;
                        state <= WAIT_LOW;
                    end
                end

                //----------------------------------
                // Wait for second byte
                //----------------------------------

                WAIT_LOW:
                begin
                    if (rx_done)
                    begin
                        packet_out[7:0] <= rx_data;
                        packet_valid <= 1'b1;
                        state <= IDLE;
                    end
                end

                //----------------------------------

                default:
                begin
                    state <= IDLE;
                end

            endcase

        end

    end

endmodule