`timescale 1ns / 1ps

module packet_sender
(
    input  wire        clk,
    input  wire        rst,

    input  wire        start,
    input  wire [15:0] packet_in,

    input  wire        tx_busy,

    output reg         tx_start,
    output reg [7:0]   tx_data,

    output reg         done
);

    //--------------------------------------------------
    // FSM States
    //--------------------------------------------------

    localparam IDLE       = 3'd0;
    localparam SEND_HIGH  = 3'd1;
    localparam WAIT_HIGH  = 3'd2;
    localparam SEND_LOW   = 3'd3;
    localparam WAIT_LOW   = 3'd4;
    localparam FINISH     = 3'd5;

    reg [2:0] state;

    //--------------------------------------------------

    always @(posedge clk)
    begin

        if(rst)
        begin
            state    <= IDLE;
            tx_start <= 0;
            tx_data  <= 0;
            done     <= 0;
        end

        else
        begin

            tx_start <= 0;
            done     <= 0;

            case(state)

            //----------------------------------
            IDLE
            //----------------------------------

            IDLE:
            begin
                if(start)
                    state <= SEND_HIGH;
            end

            //----------------------------------
            SEND HIGH BYTE
            //----------------------------------

            SEND_HIGH:
            begin
                tx_data  <= packet_in[15:8];
                tx_start <= 1'b1;
                state    <= WAIT_HIGH;
            end

            //----------------------------------
            WAIT HIGH
            //----------------------------------

            WAIT_HIGH:
            begin
                if(!tx_busy)
                    state <= SEND_LOW;
            end

            //----------------------------------
            SEND LOW BYTE
            //----------------------------------

            SEND_LOW:
            begin
                tx_data  <= packet_in[7:0];
                tx_start <= 1'b1;
                state    <= WAIT_LOW;
            end

            //----------------------------------
            WAIT LOW
            //----------------------------------

            WAIT_LOW:
            begin
                if(!tx_busy)
                    state <= FINISH;
            end

            //----------------------------------
            FINISH
            //----------------------------------

            FINISH:
            begin
                done  <= 1'b1;
                state <= IDLE;
            end

            //----------------------------------

            default:
                state <= IDLE;

            endcase

        end

    end

endmodule