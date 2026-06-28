`timescale 1ns / 1ps

module hamming_encoder
(
    input  wire [3:0] data_in,
    output wire [6:0] code_out
);

    wire p1;
    wire p2;
    wire p3;

    assign p1 = data_in[0] ^ data_in[1] ^ data_in[3];
    assign p2 = data_in[0] ^ data_in[2] ^ data_in[3];
    assign p3 = data_in[1] ^ data_in[2] ^ data_in[3];

    assign code_out =
    {
        data_in[3],    // bit7
        data_in[2],    // bit6
        data_in[1],    // bit5
        p3,            // bit4
        data_in[0],    // bit3
        p2,            // bit2
        p1             // bit1
    };

endmodule