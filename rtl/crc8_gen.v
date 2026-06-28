`timescale 1ns / 1ps

module crc8_gen
(
    input  wire clk,
    input  wire rst,

    input  wire valid,
    input  wire bit_in,

    output reg [7:0] crc
);

    wire feedback;

    assign feedback = crc[7] ^ bit_in;

    always @(posedge clk)
    begin

        if(rst)
        begin
            crc <= 8'h00;
        end

        else if(valid)
        begin

            crc[7] <= crc[6];
            crc[6] <= crc[5];
            crc[5] <= crc[4];
            crc[4] <= crc[3];
            crc[3] <= crc[2];
            crc[2] <= crc[1] ^ feedback;
            crc[1] <= crc[0] ^ feedback;
            crc[0] <= feedback;

        end

    end

endmodule