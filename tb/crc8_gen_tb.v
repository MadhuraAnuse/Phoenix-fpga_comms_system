`timescale 1ns / 1ps

module crc8_tb;

    reg clk;
    reg rst;
    reg valid;
    reg bit_in;

    wire [7:0] crc;

    integer i;

    reg [7:0] test_data;

    // DUT

    crc8_gen DUT
    (
        .clk(clk),
        .rst(rst),
        .valid(valid),
        .bit_in(bit_in),
        .crc(crc)
    );

    // Clock

    always #5 clk = ~clk;

    // Send Byte Task (MSB First)

    task send_byte;

        input [7:0] data;

        begin

            for(i = 7; i >= 0; i = i - 1)
            begin

                @(posedge clk);

                valid  = 1'b1;
                bit_in = data[i];

            end

            @(posedge clk);

            valid = 1'b0;

        end

    endtask

    // Test

    initial
    begin

        clk   = 0;
        rst   = 1;
        valid = 0;
        bit_in = 0;

        $dumpfile("waves/crc8.vcd");
        $dumpvars(0, crc8_tb);

        repeat(3) @(posedge clk);

        rst = 0;

        // Test 1

        test_data = 8'hA5;

        $display("---------------------------");
        $display("Sending %h", test_data);

        send_byte(test_data);

        @(posedge clk);

        $display("CRC = %h", crc);

        // Reset

        rst = 1;
        @(posedge clk);
        rst = 0;

        // Test 2

        test_data = 8'h3C;

        $display("---------------------------");
        $display("Sending %h", test_data);

        send_byte(test_data);

        @(posedge clk);

        $display("CRC = %h", crc);

        // Reset

        rst = 1;
        @(posedge clk);
        rst = 0;

        // Test 3

        test_data = 8'hFF;

        $display("---------------------------");
        $display("Sending %h", test_data);

        send_byte(test_data);

        @(posedge clk);

        $display("CRC = %h", crc);

        //-----------------------------------------

        #20;

        $finish;

    end

endmodule