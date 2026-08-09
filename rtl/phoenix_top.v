`timescale 1ns / 1ps

module phoenix_top
(
    input  wire        clk,
    input  wire        rst,

    // TX control
    input  wire        start,
    input  wire [3:0]  data_in,

    // Error injection
    input  wire        inject,
    input  wire [2:0]  error_pos,

    // UART
    input  wire        rx,
    output wire        tx,

    // Status
    output wire        tx_busy,

    // RX result
    output wire [3:0]  data_out,
    output wire        crc_ok,
    output wire        crc_error,
    output wire        hamming_error,
    output wire        hamming_corrected,

    output wire        data_valid
);

    //==================================================
    // TX SIDE
    //==================================================

    wire [6:0] hamming_code;

    wire [7:0] crc_generated;

    wire [15:0] tx_packet;

    wire crc_start;
    wire crc_valid;

    wire packet_start;
    wire packet_done;

    wire sender_tx_start;
    wire [7:0] sender_tx_data;

    wire uart_tx_busy;


    //==================================================
    // Hamming Encoder
    //==================================================

    hamming_encoder HAMMING_ENC
    (
        .data_in(data_in),
        .code_out(hamming_code)
    );


    //==================================================
    // CRC Generator
    // CRC is calculated over the 7 Hamming bits
    //==================================================

    reg [2:0] crc_bit_index;
    reg [1:0] crc_state;

    localparam CRC_IDLE = 2'b00;
    localparam CRC_RUN  = 2'b01;
    localparam CRC_DONE = 2'b10;

    reg crc_valid_reg;
    reg crc_packet_start;

    assign crc_start = crc_packet_start;
    assign crc_valid = crc_valid_reg;


    crc8_gen CRC_GEN
    (
        .clk(clk),
        .rst(rst),

        .valid(crc_valid),
        .bit_in(hamming_code[crc_bit_index]),

        .crc(crc_generated)
    );


    //==================================================
    // TX CRC Control
    //==================================================

    always @(posedge clk)
    begin

        if(rst)
        begin
            crc_state        <= CRC_IDLE;
            crc_bit_index    <= 3'd0;
            crc_valid_reg    <= 1'b0;
            crc_packet_start <= 1'b0;
        end

        else
        begin

            crc_valid_reg    <= 1'b0;
            crc_packet_start <= 1'b0;

            case(crc_state)

                CRC_IDLE:
                begin
                    if(start)
                    begin
                        crc_bit_index <= 3'd0;
                        crc_state <= CRC_RUN;
                    end
                end

                CRC_RUN:
                begin
                    crc_valid_reg <= 1'b1;

                    if(crc_bit_index == 3'd6)
                    begin
                        crc_state <= CRC_DONE;
                    end
                    else
                    begin
                        crc_bit_index <= crc_bit_index + 1'b1;
                    end
                end

                CRC_DONE:
                begin
                    crc_packet_start <= 1'b1;
                    crc_state <= CRC_IDLE;
                end

                default:
                begin
                    crc_state <= CRC_IDLE;
                end

            endcase

        end

    end


    //==================================================
    // Packet
    //
    // [15]    = unused/padding
    // [14:8]  = Hamming code
    // [7:0]   = CRC
    //==================================================

    assign tx_packet =
    {
        1'b0,
        hamming_code,
        crc_generated
    };


    //==================================================
    // Packet Sender
    //==================================================

    packet_sender PACKET_SENDER
    (
        .clk(clk),
        .rst(rst),

        .start(crc_packet_start),
        .packet_in(tx_packet),

        .tx_busy(uart_tx_busy),

        .tx_start(sender_tx_start),
        .tx_data(sender_tx_data),

        .done(packet_done)
    );


    //==================================================
    // UART TX
    //==================================================

    uart_tx #(
        .CLKS_PER_BIT(8)
    )
    UART_TX
    (
        .clk(clk),
        .rst(rst),

        .start(sender_tx_start),
        .data_in(sender_tx_data),

        .tx(tx),
        .busy(uart_tx_busy)
    );

    assign tx_busy = uart_tx_busy;


    //==================================================
    // RX SIDE
    //==================================================

    wire [7:0] rx_data;
    wire rx_done;

    wire [15:0] rx_packet;
    wire rx_packet_valid;


    //==================================================
    // UART RX
    //==================================================

    uart_rx #(
        .CLKS_PER_BIT(8)
    )
    UART_RX
    (
        .clk(clk),
        .rst(rst),

        .rx(rx),

        .data_out(rx_data),
        .done(rx_done),

        .busy()
    );


    //==================================================
    // Packet Receiver
    //==================================================

    packet_receiver PACKET_RECEIVER
    (
        .clk(clk),
        .rst(rst),

        .rx_data(rx_data),
        .rx_done(rx_done),

        .packet_out(rx_packet),
        .packet_valid(rx_packet_valid)
    );


    //==================================================
    // Extract Hamming + CRC
    //==================================================

    wire [6:0] received_hamming;
    wire [7:0] received_crc;

    assign received_hamming = rx_packet[14:8];
    assign received_crc     = rx_packet[7:0];


    //==================================================
    // Error Injector
    //==================================================

    wire [6:0] corrupted_hamming;

    error_injector ERROR_INJECTOR
    (
        .code_in(received_hamming),

        .inject(inject),
        .error_pos(error_pos),

        .code_out(corrupted_hamming)
    );


    //==================================================
    // Hamming Decoder
    //==================================================

    wire [3:0] decoded_data;
    wire hamming_error_wire;
    wire hamming_corrected_wire;

    hamming_decoder HAMMING_DEC
    (
        .code_in(corrupted_hamming),

        .data_out(decoded_data),
        .error(hamming_error_wire),
        .corrected(hamming_corrected_wire)
    );

    assign data_out          = decoded_data;
    assign hamming_error    = hamming_error_wire;
    assign hamming_corrected = hamming_corrected_wire;


    //==================================================
    // CRC Checker
    //==================================================

    reg [2:0] check_bit_index;

    reg [1:0] check_state;

    localparam CHECK_IDLE = 2'b00;
    localparam CHECK_RUN  = 2'b01;
    localparam CHECK_WAIT = 2'b10;

    reg check_valid;
    reg check_now;

    wire [7:0] crc_calculated;

    crc8_check CRC_CHECK
    (
        .clk(clk),
        .rst(rst),

        .valid(check_valid),

        .bit_in(corrupted_hamming[check_bit_index]),

        .crc_received(received_crc),

        .check(check_now),

        .crc_ok(crc_ok),

        .crc_calc(crc_calculated)
    );


    //==================================================
    // CRC Checker Control
    //==================================================

    always @(posedge clk)
    begin

        if(rst)
        begin
            check_state     <= CHECK_IDLE;
            check_bit_index <= 3'd0;
            check_valid     <= 1'b0;
            check_now       <= 1'b0;
        end

        else
        begin

            check_valid <= 1'b0;
            check_now   <= 1'b0;

            case(check_state)

                CHECK_IDLE:
                begin
                    if(rx_packet_valid)
                    begin
                        check_bit_index <= 3'd0;
                        check_state <= CHECK_RUN;
                    end
                end

                CHECK_RUN:
                begin
                    check_valid <= 1'b1;

                    if(check_bit_index == 3'd6)
                    begin
                        check_state <= CHECK_WAIT;
                    end
                    else
                    begin
                        check_bit_index <= check_bit_index + 1'b1;
                    end
                end

                CHECK_WAIT:
                begin
                    check_now <= 1'b1;
                    check_state <= CHECK_IDLE;
                end

                default:
                begin
                    check_state <= CHECK_IDLE;
                end

            endcase

        end

    end


    //==================================================
    // CRC Error
    //==================================================

    assign crc_error = !crc_ok;


    //==================================================
    // Data Valid
    //==================================================

    assign data_valid = rx_packet_valid;

endmodule