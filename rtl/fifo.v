`timescale 1ns / 1ps

module fifo
#(
    parameter DATA_WIDTH = 8,
    parameter DEPTH = 16
)
(
    input wire clk,
    input wire rst,

    input wire wr_en,
    input wire rd_en,

    input wire [DATA_WIDTH-1:0] data_in,

    output reg [DATA_WIDTH-1:0] data_out,

    output wire full,
    output wire empty
);

    localparam ADDR_WIDTH = $clog2(DEPTH);
    
    // Memory

    reg [DATA_WIDTH-1:0] mem [0:DEPTH-1];

    // Pointers

    reg [ADDR_WIDTH:0] wr_ptr;
    reg [ADDR_WIDTH:0] rd_ptr;

    // Empty / Full Logic

    assign empty = (wr_ptr == rd_ptr);

    assign full =
        (wr_ptr[ADDR_WIDTH] != rd_ptr[ADDR_WIDTH]) &&
        (wr_ptr[ADDR_WIDTH-1:0] == rd_ptr[ADDR_WIDTH-1:0]);


    // FIFO Logic

    always @(posedge clk)
    begin

        if(rst)
        begin
            wr_ptr   <= 0;
            rd_ptr   <= 0;
            data_out <= 0;
        end

        else
        begin

            // Write

            if(wr_en && !full)
            begin
                mem[wr_ptr[ADDR_WIDTH-1:0]] <= data_in;
                wr_ptr <= wr_ptr + 1;
            end

            // Read

            if(rd_en && !empty)
            begin
                data_out <= mem[rd_ptr[ADDR_WIDTH-1:0]];
                rd_ptr <= rd_ptr + 1;
            end

        end

    end

endmodule