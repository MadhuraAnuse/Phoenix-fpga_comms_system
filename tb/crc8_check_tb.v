`timescale 1ns / 1ps

module crc8_check_tb;

    reg clk;
    reg rst;

    reg valid;
    reg bit_in;

    reg check;

    reg [7:0] crc_received;

    wire crc_ok;
    wire [7:0] crc_calc;

    integer i;

    reg [7:0] test_data;

    crc8_check DUT
    (
        .clk(clk),
        .rst(rst),
        .valid(valid),
        .bit_in(bit_in),
        .crc_received(crc_received),
        .check(check),
        .crc_ok(crc_ok),
        .crc_calc(crc_calc)
    );

    always #5 clk = ~clk;

    task send_byte;

        input [7:0] data;

        begin

            for(i=7;i>=0;i=i-1)
            begin
                @(posedge clk);

                valid = 1'b1;
                bit_in = data[i];
            end

            @(posedge clk);

            valid = 1'b0;

        end

    endtask

    initial
    begin

        clk = 0;
        rst = 1;
        valid = 0;
        bit_in = 0;
        check = 0;

        $dumpfile("waves/crc8_check.vcd");
        $dumpvars(0,crc8_check_tb);

        repeat(3) @(posedge clk);

        rst = 0;

        // PASS TEST

        test_data = 8'hA5;

        crc_received = 8'hB9;

        send_byte(test_data);

        @(posedge clk);

        check = 1;

        @(posedge clk);

        check = 0;

        if(crc_ok)
            $display("PASS TEST : PASS");
        else
            $display("PASS TEST : FAIL");

        // Reset

        rst = 1;
        @(posedge clk);
        rst = 0;

        // FAIL TEST

        test_data = 8'hA5;

        crc_received = 8'h00;

        send_byte(test_data);

        @(posedge clk);

        check = 1;

        @(posedge clk);

        check = 0;

        if(crc_ok)
            $display("FAIL TEST : FAIL");
        else
            $display("FAIL TEST : PASS");

        #20;

        $finish;

    end

endmodule