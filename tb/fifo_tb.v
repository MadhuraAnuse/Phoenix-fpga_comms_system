`timescale 1ns / 1ps

module fifo_tb;

    parameter DATA_WIDTH = 8;
    parameter DEPTH = 16;

    reg clk;
    reg rst;

    reg wr_en;
    reg rd_en;

    reg [DATA_WIDTH-1:0] data_in;

    wire [DATA_WIDTH-1:0] data_out;

    wire full;
    wire empty;

    // DUT

    fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH)
    )
    DUT
    (
        .clk(clk),
        .rst(rst),
        .wr_en(wr_en),
        .rd_en(rd_en),
        .data_in(data_in),
        .data_out(data_out),
        .full(full),
        .empty(empty)
    );

    // Clock
    always #5 clk = ~clk;

    // Write Task

    task write_fifo;

        input [7:0] value;

        begin

            @(posedge clk);

            wr_en   = 1;
            data_in = value;

            @(posedge clk);

            wr_en = 0;

        end

    endtask

    // Read Task
    task read_fifo;

        begin

            @(posedge clk);

            rd_en = 1;

            @(posedge clk);

            rd_en = 0;

        end

    endtask

    // Test
    initial
    begin

        clk     = 0;
        rst     = 1;

        wr_en   = 0;
        rd_en   = 0;

        data_in = 0;

        $dumpfile("waves/fifo.vcd");
        $dumpvars(0,fifo_tb);

        // Reset

        repeat(5) @(posedge clk);

        rst = 0;

        // Write Data

        $display("----------------------------");
        $display("Writing FIFO");
        $display("----------------------------");

        write_fifo(8'h11);
        write_fifo(8'h22);
        write_fifo(8'h33);
        write_fifo(8'h44);
        write_fifo(8'h55);

        // Read Data

        $display("----------------------------");
        $display("Reading FIFO");
        $display("----------------------------");

        read_fifo();
        $display("Read = %h", data_out);

        read_fifo();
        $display("Read = %h", data_out);

        read_fifo();
        $display("Read = %h", data_out);

        read_fifo();
        $display("Read = %h", data_out);

        read_fifo();
        $display("Read = %h", data_out);

        //------------------------
        // Status
        //------------------------

        $display("----------------------------");
        $display("Empty = %b", empty);
        $display("Full  = %b", full);
        $display("----------------------------");

        #20;

        $finish;

    end

endmodule