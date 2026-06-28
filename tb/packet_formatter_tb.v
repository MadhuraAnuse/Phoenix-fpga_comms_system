`timescale 1ns / 1ps

module packet_formatter_tb;

    reg  [6:0] hamming_code;
    reg  [7:0] crc;

    wire [15:0] packet_out;

    packet_formatter DUT
    (
        .hamming_code(hamming_code),
        .crc(crc),
        .packet_out(packet_out)
    );

    initial
    begin

        $dumpfile("waves/packet_formatter.vcd");
        $dumpvars(0, packet_formatter_tb);


        hamming_code = 7'b1010010;
        crc          = 8'hB9;

        #10;

        $display("------------------------------");
        $display("Hamming : %b", hamming_code);
        $display("CRC     : %h", crc);
        $display("Packet  : %b", packet_out);


        hamming_code = 7'b0011110;
        crc          = 8'hD3;

        #10;

        $display("------------------------------");
        $display("Hamming : %b", hamming_code);
        $display("CRC     : %h", crc);
        $display("Packet  : %b", packet_out);


        #20;
        $finish;

    end

endmodule