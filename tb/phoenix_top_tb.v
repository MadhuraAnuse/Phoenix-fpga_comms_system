`timescale 1ns / 1ps

module phoenix_top_tb;

    //==================================================
    // Signals
    //==================================================

    reg clk;
    reg rst;

    reg start;
    reg [3:0] data_in;

    reg inject;
    reg [2:0] error_pos;

    wire tx;
    wire rx;

    wire tx_busy;

    wire [3:0] data_out;

    wire crc_ok;
    wire crc_error;

    wire hamming_error;
    wire hamming_corrected;

    wire data_valid;


    //==================================================
    // UART Loopback
    //==================================================

    assign rx = tx;


    //==================================================
    // DUT
    //==================================================

    phoenix_top DUT
    (
        .clk(clk),
        .rst(rst),

        .start(start),
        .data_in(data_in),

        .inject(inject),
        .error_pos(error_pos),

        .rx(rx),
        .tx(tx),

        .tx_busy(tx_busy),

        .data_out(data_out),

        .crc_ok(crc_ok),
        .crc_error(crc_error),

        .hamming_error(hamming_error),
        .hamming_corrected(hamming_corrected),

        .data_valid(data_valid)
    );


    //==================================================
    // Clock
    //==================================================

    always #5 clk = ~clk;


    //==================================================
    // Task: Send Data
    //==================================================

    task send_data;

        input [3:0] value;

        begin

            @(negedge clk);

            data_in = value;
            start   = 1'b1;

            @(negedge clk);

            start = 1'b0;

        end

    endtask


    //==================================================
    // Test
    //==================================================

    initial
    begin

        clk = 1'b0;
        rst = 1'b1;

        start = 1'b0;
        data_in = 4'h0;

        inject = 1'b0;
        error_pos = 3'd0;


        //================================================
        // Waveform
        //================================================

        $dumpfile("waves/phoenix_top.vcd");
        $dumpvars(0, phoenix_top_tb);


        //================================================
        // Reset
        //================================================

        repeat(5)
            @(posedge clk);

        rst = 1'b0;


        //================================================
        // TEST 1
        // No Error
        //================================================

        $display("");
        $display("======================================");
        $display("TEST 1 : NORMAL TRANSMISSION");
        $display("======================================");

        send_data(4'b1010);

        wait(data_valid);

        #1;

        $display("Original Data  = %b", 4'b1010);
        $display("Received Data  = %b", data_out);
        $display("CRC OK         = %b", crc_ok);
        $display("Hamming Error  = %b", hamming_error);

        if(data_out == 4'b1010)
            $display("TEST 1 PASS");
        else
            $display("TEST 1 FAIL");


        //================================================
        // Wait
        //================================================

        repeat(20)
            @(posedge clk);


        //================================================
        // TEST 2
        // Single Bit Error
        //================================================

        $display("");
        $display("======================================");
        $display("TEST 2 : SINGLE BIT ERROR");
        $display("======================================");

        // Inject error into Hamming bit 2

        inject = 1'b1;
        error_pos = 3'd2;

        send_data(4'b1010);

        wait(data_valid);

        #1;

        $display("Original Data      = %b", 4'b1010);
        $display("Received Data      = %b", data_out);
        $display("CRC OK             = %b", crc_ok);
        $display("Hamming Error      = %b", hamming_error);
        $display("Hamming Corrected  = %b", hamming_corrected);

        if(data_out == 4'b1010)
            $display("TEST 2 PASS");
        else
            $display("TEST 2 FAIL");


        //================================================
        // Disable Error Injection
        //================================================

        inject = 1'b0;
        error_pos = 3'd0;


        repeat(20)
            @(posedge clk);


        //================================================
        // TEST 3
        // Different Data
        //================================================

        $display("");
        $display("======================================");
        $display("TEST 3 : DIFFERENT DATA");
        $display("======================================");

        send_data(4'b0110);

        wait(data_valid);

        #1;

        $display("Original Data  = %b", 4'b0110);
        $display("Received Data  = %b", data_out);
        $display("CRC OK         = %b", crc_ok);
        $display("Hamming Error  = %b", hamming_error);

        if(data_out == 4'b0110)
            $display("TEST 3 PASS");
        else
            $display("TEST 3 FAIL");


        //================================================
        // Finish
        //================================================

        $display("");
        $display("======================================");
        $display("PHOENIX SYSTEM TEST COMPLETE");
        $display("======================================");

        #100;

        $finish;

    end

endmodule