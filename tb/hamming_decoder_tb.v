`timescale 1ns / 1ps

module hamming_decoder_tb;

    reg  [6:0] code_in;

    wire [3:0] data_out;
    wire error;
    wire corrected;

    // DUT

    hamming_decoder DUT
    (
        .code_in(code_in),
        .data_out(data_out),
        .error(error),
        .corrected(corrected)
    );

    // Test

    initial
    begin

        $dumpfile("waves/hamming_decoder.vcd");
        $dumpvars(0,hamming_decoder_tb);

        $display("-----------------------------------------------");
        $display("Code In    Data    Error Corrected");
        $display("-----------------------------------------------");

        // No Error

        code_in = 7'b1010010;   // Encoded form of 1010

        #10;

        $display("%b    %b      %b        %b",
                 code_in,
                 data_out,
                 error,
                 corrected);

        // Flip Bit 0

        code_in = 7'b1010011;

        #10;

        $display("%b    %b      %b        %b",
                 code_in,
                 data_out,
                 error,
                 corrected);

        // Flip Bit 3

        code_in = 7'b1011010;

        #10;

        $display("%b    %b      %b        %b",
                 code_in,
                 data_out,
                 error,
                 corrected);

        // Flip Bit 6

        code_in = 7'b0010010;

        #10;

        $display("%b    %b      %b        %b",
                 code_in,
                 data_out,
                 error,
                 corrected);


        #20;

        $finish;

    end

endmodule