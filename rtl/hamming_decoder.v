`timescale 1ns / 1ps

module hamming_decoder
(
    input  wire [6:0] code_in,

    output reg  [3:0] data_out,
    output reg        error,
    output reg        corrected
);

    reg [6:0] corrected_code;

    reg s1;
    reg s2;
    reg s3;

    reg [2:0] syndrome;

    always @(*)
    begin

        // Calculate Syndrome

        s1 = code_in[0] ^ code_in[2] ^ code_in[4] ^ code_in[6];
        s2 = code_in[1] ^ code_in[2] ^ code_in[5] ^ code_in[6];
        s3 = code_in[3] ^ code_in[4] ^ code_in[5] ^ code_in[6];

        syndrome = {s3,s2,s1};

        // Default

        corrected_code = code_in;

        error = 1'b0;
        corrected = 1'b0;

        // Correct Error

        if(syndrome != 3'b000)
        begin

            error = 1'b1;

            case(syndrome)

                3'b001 : corrected_code[0] = ~corrected_code[0];
                3'b010 : corrected_code[1] = ~corrected_code[1];
                3'b011 : corrected_code[2] = ~corrected_code[2];
                3'b100 : corrected_code[3] = ~corrected_code[3];
                3'b101 : corrected_code[4] = ~corrected_code[4];
                3'b110 : corrected_code[5] = ~corrected_code[5];
                3'b111 : corrected_code[6] = ~corrected_code[6];

            endcase

            corrected = 1'b1;

        end

        // Extract Original Data

        data_out[0] = corrected_code[2];
        data_out[1] = corrected_code[4];
        data_out[2] = corrected_code[5];
        data_out[3] = corrected_code[6];

    end

endmodule