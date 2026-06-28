`timescale 1ns / 1ps

module hamming_system_tb;

    reg  [3:0] data_in;

    reg        inject;
    reg  [2:0] error_pos;

    wire [6:0] encoded;
    wire [6:0] corrupted;
    wire [3:0] decoded;

    wire error;
    wire corrected;

    integer d;
    integer b;

    //--------------------------------------------------
    // DUTs
    //--------------------------------------------------

    hamming_encoder ENC
    (
        .data_in(data_in),
        .code_out(encoded)
    );

    error_injector ERR
    (
        .code_in(encoded),
        .inject(inject),
        .error_pos(error_pos),
        .code_out(corrupted)
    );

    hamming_decoder DEC
    (
        .code_in(corrupted),
        .data_out(decoded),
        .error(error),
        .corrected(corrected)
    );

    //--------------------------------------------------
    // Test
    //--------------------------------------------------

    initial
    begin

        $dumpfile("waves/hamming_system.vcd");
        $dumpvars(0,hamming_system_tb);

        $display("===============================================");
        $display(" Hamming System Verification");
        $display("===============================================");

        //------------------------------------------
        // Test all 16 input values
        //------------------------------------------

        for(d = 0; d < 16; d = d + 1)
        begin

            data_in = d[3:0];

            //--------------------------
            // No Error
            //--------------------------

            inject = 0;
            error_pos = 0;

            #10;

            if(decoded == data_in)
                $display("PASS  Data=%b  No Error", data_in);
            else
                $display("FAIL  Data=%b", data_in);

            //--------------------------
            // Flip every bit
            //--------------------------

            inject = 1;

            for(b = 0; b < 7; b = b + 1)
            begin

                error_pos = b;

                #10;

                if(decoded == data_in)
                    $display("PASS  Data=%b  Error Bit=%0d", data_in, b);
                else
                    $display("FAIL  Data=%b  Error Bit=%0d", data_in, b);

            end

        end

        $display("-----------------------------------------------");
        $display("Simulation Complete");
        $display("-----------------------------------------------");

        #20;

        $finish;

    end

endmodule