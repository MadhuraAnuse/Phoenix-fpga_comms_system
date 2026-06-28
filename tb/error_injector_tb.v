`timescale 1ns / 1ps

module error_injector_tb;

    reg  [6:0] code_in;
    reg        inject;
    reg  [2:0] error_pos;

    wire [6:0] code_out;

    integer i;

    // DUT

    error_injector DUT
    (
        .code_in(code_in),
        .inject(inject),
        .error_pos(error_pos),
        .code_out(code_out)
    );

    // Test

    initial
    begin

        $dumpfile("waves/error_injector.vcd");
        $dumpvars(0,error_injector_tb);

        code_in = 7'b1010010;

        // No Error

        inject = 0;
        error_pos = 0;

        #10;

        $display("--------------------------------");
        $display("Original : %b", code_in);
        $display("Output   : %b", code_out);

        // Flip Every Bit

        inject = 1;

        for(i = 0; i < 7; i = i + 1)
        begin

            error_pos = i;

            #10;

            $display("--------------------------------");
            $display("Bit %0d Flipped", i);
            $display("Output : %b", code_out);

        end

        #20;

        $finish;

    end

endmodule