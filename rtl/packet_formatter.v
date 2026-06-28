`timescale 1ns / 1ps

module packet_formatter
(
    input  wire [6:0] hamming_code,
    input  wire [7:0] crc,

    output wire [15:0] packet_out
);

    assign packet_out =
    {
        1'b0,
        hamming_code,
        crc
    };

endmodule