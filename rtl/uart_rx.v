`timescale 1ns / 1ps

module uart_rx
#(
    parameter CLKS_PER_BIT = 8
)
(
    input  wire       clk,
    input  wire       rst,

    input  wire       rx,

    output reg [7:0]  data_out,
    output reg        done,
    output reg        busy
);

    // One-Hot States

    localparam IDLE  = 4'b0001;
    localparam START = 4'b0010;
    localparam DATA  = 4'b0100;
    localparam STOP  = 4'b1000;

    reg [3:0] state;

    reg [2:0] bit_index;

    localparam COUNT_WIDTH = $clog2(CLKS_PER_BIT);
    reg [COUNT_WIDTH-1:0] clk_count;


    always @(posedge clk)
    begin

        if(rst)
        begin

            state <= IDLE;

            data_out <= 8'd0;

            bit_index <= 3'd0;

            clk_count <= 0;

            done <= 1'b0;

            busy <= 1'b0;

        end

        else
        begin

            done <= 1'b0;

            case(state)

            // IDLE

            IDLE:
            begin

                busy <= 1'b0;

                clk_count <= 0;

                bit_index <= 0;

                if(rx == 1'b0)
                begin
                    busy <= 1'b1;
                    state <= START;
                end

            end

            // START

            START:
            begin

                if(clk_count == (CLKS_PER_BIT/2)-1)
                begin

                    if(rx == 1'b0)
                    begin
                        clk_count <= 0;
                        state <= DATA;
                    end

                    else
                    begin
                        state <= IDLE;
                    end

                end

                else
                begin
                    clk_count <= clk_count + 1;
                end

            end

            // DATA

            DATA:
            begin

                if(clk_count == CLKS_PER_BIT-1)
                begin

                    clk_count <= 0;

                    data_out[bit_index] <= rx;

                    if(bit_index == 3'd7)
                    begin
                        bit_index <= 0;
                        state <= STOP;
                    end

                    else
                    begin
                        bit_index <= bit_index + 1;
                    end

                end

                else
                begin
                    clk_count <= clk_count + 1;
                end

            end

            // STOP

            STOP:
            begin

                if(clk_count == CLKS_PER_BIT-1)
                begin

                    clk_count <= 0;

                    busy <= 1'b0;

                    done <= 1'b1;

                    state <= IDLE;

                end

                else
                begin
                    clk_count <= clk_count + 1;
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