`timescale 1ns / 1ps

module hamming_encoder_tb;

    reg  [3:0] data_in;
    wire [6:0] code_out;

    integer i;

    // DUT

    hamming_encoder DUT
    (
        .data_in(data_in),
        .code_out(code_out)
    );

    // Test

    initial
    begin

        $dumpfile("waves/hamming_encoder.vcd");
        $dumpvars(0, hamming_encoder_tb);

        $display(" Data    Encoded");

        for(i = 0; i < 16; i = i + 1)
        begin

            data_in = i[3:0];

            #10;

            $display(" %b      %b", data_in, code_out);

        end


        #10;

        $finish;

    end

endmodule