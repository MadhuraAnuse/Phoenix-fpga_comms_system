`timescale 1ns / 1ps

module packet_receiver_tb;

    parameter CLKS_PER_BIT = 8;

    reg clk;
    reg rst;

    reg start;
    reg [7:0] tx_data;

    wire tx;
    wire tx_busy;

    wire [7:0] rx_data;
    wire rx_done;
    wire rx_busy;

    wire [15:0] packet_out;
    wire packet_valid;

    // UART TX
    uart_tx #(
        .CLKS_PER_BIT(CLKS_PER_BIT)
    )
    TX (
        .clk(clk),
        .rst(rst),
        .start(start),
        .data_in(tx_data),
        .tx(tx),
        .busy(tx_busy)
    );

    // UART RX
    uart_rx #(
        .CLKS_PER_BIT(CLKS_PER_BIT)
    )
    RX (
        .clk(clk),
        .rst(rst),
        .rx(tx),
        .data_out(rx_data),
        .done(rx_done),
        .busy(rx_busy)
    );

    // Packet Receiver
    packet_receiver PR (
        .clk(clk),
        .rst(rst),
        .rx_data(rx_data),
        .rx_done(rx_done),
        .packet_out(packet_out),
        .packet_valid(packet_valid)
    );

    // Clock
    always #5 clk = ~clk;


    // Send one byte
    task send_byte;

        input [7:0] data;

        begin

            // Wait until TX is idle
            @(posedge clk);
            while(tx_busy)
                @(posedge clk);

            // Start transmission
            tx_data <= data;
            start <= 1'b1;

            @(posedge clk);

            start <= 1'b0;

            // Wait until transmission finishes
            while(tx_busy)
                @(posedge clk);

        end

    endtask


    // Test
    initial
    begin

        clk = 0;
        rst = 1;

        start = 0;
        tx_data = 0;

        $dumpfile("waves/packet_receiver.vcd");
        $dumpvars(0, packet_receiver_tb);

        // Reset
        repeat(5)
            @(posedge clk);

        rst = 0;

        $display("----------------------------------");
        $display("Sending Packet: A5 3C");
        $display("----------------------------------");

        // Send first byte
        send_byte(8'hA5);

        // Small gap
        repeat(2)
            @(posedge clk);

        // Send second byte
        send_byte(8'h3C);

        // Wait for packet
        @(posedge packet_valid);

        #1;

        $display("Packet = %h", packet_out);

        if(packet_out == 16'hA53C)
            $display("PASS");
        else
            $display("FAIL");

        $display("----------------------------------");

        #50;

        $finish;

    end

endmodule