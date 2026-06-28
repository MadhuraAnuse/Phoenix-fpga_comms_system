`timescale 1ns / 1ps

module crc8_check
(
    input  wire       clk,
    input  wire       rst,

    input  wire       valid,
    input  wire       bit_in,

    input  wire [7:0] crc_received,

    input  wire       check,

    output reg        crc_ok,
    output reg [7:0]  crc_calc
);

    wire feedback;

    assign feedback = crc_calc[7] ^ bit_in;

    always @(posedge clk)
    begin

        if(rst)
        begin
            crc_calc <= 8'h00;
            crc_ok   <= 1'b0;
        end

        else
        begin

            if(valid)
            begin
                crc_calc[7] <= crc_calc[6];
                crc_calc[6] <= crc_calc[5];
                crc_calc[5] <= crc_calc[4];
                crc_calc[4] <= crc_calc[3];
                crc_calc[3] <= crc_calc[2];
                crc_calc[2] <= crc_calc[1] ^ feedback;
                crc_calc[1] <= crc_calc[0] ^ feedback;
                crc_calc[0] <= feedback;
            end

            if(check)
            begin
                if(crc_calc == crc_received)
                    crc_ok <= 1'b1;
                else
                    crc_ok <= 1'b0;
            end

        end

    end

endmodule