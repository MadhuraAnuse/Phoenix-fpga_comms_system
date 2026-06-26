module uart_tx
#(
    parameter CLKS_PER_BIT = 8
)
(
    input  wire       clk,
    input  wire       rst,

    input  wire       start,
    input  wire [7:0] data_in,

    output reg        tx,
    output reg        busy
);

    // State Encoding (One-Hot)


    localparam IDLE  = 4'b0001;
    localparam START = 4'b0010;
    localparam DATA  = 4'b0100;
    localparam STOP  = 4'b1000;

    // Internal Registers

    reg [3:0] state;

    reg [7:0] tx_data;

    reg [2:0] bit_index;

   localparam COUNT_WIDTH = $clog2(CLKS_PER_BIT);
   reg [COUNT_WIDTH-1:0] clk_count;

    // UART Transmitter FSM

    always @(posedge clk)
    begin

        if (rst)
        begin
            state      <= IDLE;
            tx         <= 1'b1;
            busy       <= 1'b0;

            tx_data    <= 8'd0;
            bit_index  <= 3'd0;
            clk_count  <= 0;
        end

        else
        begin

            case (state)

            // IDLE
            IDLE:
            begin
                tx <= 1'b1;
                busy <= 1'b0;

                clk_count <= 0;
                bit_index <= 0;

                if(start)
                begin
                    busy <= 1'b1;
                    tx_data <= data_in;
                    state <= START;
                end
            end

            // START BIT
            START:
            begin
                tx <= 1'b0;

                if(clk_count == CLKS_PER_BIT-1)
                begin
                    clk_count <= 0;
                    state <= DATA;
                end
                else
                begin
                    clk_count <= clk_count + 1;
                end
            end

            // DATA BITS

            DATA:
            begin

                tx <= tx_data[bit_index];

                if(clk_count == CLKS_PER_BIT-1)
                begin
                    clk_count <= 0;

                    if(bit_index == 3'd7)
                    begin
                        bit_index <= 0;
                        state <= STOP;
                    end
                    else
                    begin
                        bit_index <= bit_index + 1;
                    end

                end

                else
                begin
                    clk_count <= clk_count + 1;
                end

            end

            // STOP BIT

            STOP:
            begin

                tx <= 1'b1;

                if(clk_count == CLKS_PER_BIT-1)
                begin
                    clk_count <= 0;
                    busy <= 1'b0;
                    state <= IDLE;
                end
                else
                begin
                    clk_count <= clk_count + 1;
                end

            end

            // Safety

            default:
            begin
                state <= IDLE;
            end

            endcase

        end

    end

endmodule