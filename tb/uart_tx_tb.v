`timescale 1ns / 1ps

//============================================================
// Testbench : UART Transmitter
// Project   : Digital Communication System
//============================================================

module uart_tx_tb;

    //--------------------------------------------------------
    // Parameters
    //--------------------------------------------------------

    parameter CLKS_PER_BIT = 8;

    //--------------------------------------------------------
    // Testbench Signals
    //--------------------------------------------------------

    reg clk;
    reg rst;
    reg start;
    reg [7:0] data_in;

    wire tx;
    wire busy;

    //--------------------------------------------------------
    // DUT Instantiation
    //--------------------------------------------------------

    uart_tx #(
        .CLKS_PER_BIT(CLKS_PER_BIT)
    ) dut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .data_in(data_in),
        .tx(tx),
        .busy(busy)
    );

    //--------------------------------------------------------
    // Clock Generation (10 ns Period)
    //--------------------------------------------------------

    always #5 clk = ~clk;

    //--------------------------------------------------------
    // Stimulus
    //--------------------------------------------------------

    initial begin

        // Initialize signals
        clk     = 0;
        rst     = 1;
        start   = 0;
        data_in = 8'h00;

        // Generate waveform
        $dumpfile("uart_tx.vcd");
        $dumpvars(0, uart_tx_tb);

        // Hold reset
        #20;
        rst = 0;

        // Wait a little
        #20;

        //----------------------------------------------------
        // Transmit 0xA5
        //----------------------------------------------------

        data_in = 8'hA5;
        start   = 1;

        #10;
        start = 0;

        // Wait for transmission to complete
        wait(busy == 0);

        #50;

        //----------------------------------------------------
        // Transmit 0x3C
        //----------------------------------------------------

        data_in = 8'h3C;
        start   = 1;

        #10;
        start = 0;

        wait(busy == 0);

        #100;

        $display("--------------------------------");
        $display("Simulation Completed Successfully");
        $display("--------------------------------");

        $finish;

    end

endmodule