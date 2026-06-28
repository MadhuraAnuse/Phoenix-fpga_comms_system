`timescale 1ns / 1ps

module uart_loopback_tb;

    parameter CLKS_PER_BIT = 8;

    reg clk;
    reg rst;

    reg start;
    reg [7:0] tx_data;

    wire tx;
    wire busy_tx;

    wire [7:0] rx_data;
    wire done_rx;
    wire busy_rx;

    //--------------------------------------------------
    // UART TX
    //--------------------------------------------------

    uart_tx
    #(
        .CLKS_PER_BIT(CLKS_PER_BIT)
    )
    TX
    (
        .clk(clk),
        .rst(rst),

        .start(start),
        .data_in(tx_data),

        .tx(tx),
        .busy(busy_tx)
    );

    //--------------------------------------------------
    // UART RX
    //--------------------------------------------------

    uart_rx
    #(
        .CLKS_PER_BIT(CLKS_PER_BIT)
    )
    RX
    (
        .clk(clk),
        .rst(rst),

        .rx(tx),

        .data_out(rx_data),
        .done(done_rx),
        .busy(busy_rx)
    );

    //--------------------------------------------------
    // Clock
    //--------------------------------------------------

    always #5 clk = ~clk;

    //--------------------------------------------------
    // Send Task
    //--------------------------------------------------

    task send_byte;

        input [7:0] data;

        begin

            @(posedge clk);

            tx_data = data;
            start   = 1;

            @(posedge clk);

            start = 0;

            wait(done_rx);

            @(posedge clk);

            if(rx_data == data)
                $display("PASS  Sent=%h  Received=%h", data, rx_data);
            else
                $display("FAIL  Sent=%h  Received=%h", data, rx_data);

        end

    endtask

    //--------------------------------------------------
    // Test
    //--------------------------------------------------

    initial
    begin

        clk = 0;
        rst = 1;

        start = 0;
        tx_data = 0;

        $dumpfile("waves/uart_loopback.vcd");
        $dumpvars(0, uart_loopback_tb);

        repeat(5) @(posedge clk);

        rst = 0;

        send_byte(8'h55);
        send_byte(8'hA5);
        send_byte(8'h3C);
        send_byte(8'hFF);

        #100;

        $finish;

    end

endmodule