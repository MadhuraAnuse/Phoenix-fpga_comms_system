`timescale 1ns / 1ps

module error_injector
(
    input  wire [6:0] code_in,

    input  wire       inject,
    input  wire [2:0] error_pos,

    output reg  [6:0] code_out
);

    always @(*)
    begin

        code_out = code_in;

        if(inject)
        begin
            code_out[error_pos] = ~code_in[error_pos];
        end

    end

endmodule