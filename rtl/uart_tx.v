
module uart_tx (
    input wire clk,
    input wire wr_enb,
    input wire enb,
    input wire rst,
    input wire [7:0] data_in,
    output reg tx,
    output wire busy
);

    reg [1:0] state;
    reg [2:0] index;
    reg [7:0] data;

    parameter IDLE  = 2'b00;
    parameter START = 2'b01;
    parameter DATA  = 2'b10;
    parameter STOP  = 2'b11;

    always @(posedge clk) begin

        if (rst) begin
            state <= IDLE;
            tx    <= 1'b1;
            index <= 3'd0;
            data  <= 8'd0;
        end

        else begin

            case (state)

                IDLE: begin
                    tx <= 1'b1;

                    if (wr_enb) begin
                        data  <= data_in;
                        index <= 3'd0;
                        state <= START;
                    end
                end

                START: begin
                    if (enb) begin
                        tx    <= 1'b0;
                        state <= DATA;
                    end
                end

                DATA: begin
                    if (enb) begin

                        tx <= data[index];

                        if (index == 3'd7) begin
                            state <= STOP;
                        end
                        else begin
                            index <= index + 1'b1;
                        end

                    end
                end

                STOP: begin
                    if (enb) begin
                        tx    <= 1'b1;
                        state <= IDLE;
                    end
                end

                default: begin
                    state <= IDLE;
                    tx    <= 1'b1;
                end

            endcase
        end
    end

    assign busy = (state != IDLE);

endmodule
