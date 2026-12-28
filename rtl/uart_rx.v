
module uart_rx (
    input wire clk,
    input wire rx,
    input wire rst,
    input wire rdy_cr,
    input wire clk_en,
    output reg [7:0] data_out,
    output reg rdy
);

    reg [1:0] state;
    reg [2:0] index;
    reg [7:0] temp_reg;
    reg [3:0] sample;

    reg rx_sync1;
    reg rx_sync2;

    parameter IDLE  = 2'b00;
    parameter START = 2'b01;
    parameter DATA  = 2'b10;
    parameter STOP  = 2'b11;

    // Synchronize asynchronous RX input
    always @(posedge clk) begin
        if (rst) begin
            rx_sync1 <= 1'b1;
            rx_sync2 <= 1'b1;
        end
        else begin
            rx_sync1 <= rx;
            rx_sync2 <= rx_sync1;
        end
    end

    // Receiver FSM
    always @(posedge clk) begin

        if (rst) begin
            state    <= IDLE;
            index    <= 3'd0;
            sample   <= 4'd0;
            temp_reg <= 8'd0;
            data_out <= 8'd0;
            rdy      <= 1'b0;
        end

        else begin

            if (rdy_cr)
                rdy <= 1'b0;

            case (state)

                IDLE: begin
                    sample <= 4'd0;

                    if (rx_sync2 == 1'b0) begin
                        state  <= START;
                        sample <= 4'd0;
                    end
                end

                START: begin
                    if (clk_en) begin

                        if (sample == 4'd7) begin

                            if (rx_sync2 == 1'b0) begin
                                state    <= DATA;
                                sample   <= 4'd0;
                                index    <= 3'd0;
                                temp_reg <= 8'd0;
                            end
                            else begin
                                state  <= IDLE;
                                sample <= 4'd0;
                            end

                        end
                        else begin
                            sample <= sample + 1'b1;
                        end

                    end
                end

                DATA: begin
                    if (clk_en) begin

                        if (sample == 4'd15) begin

                            sample <= 4'd0;
                            temp_reg[index] <= rx_sync2;

                            if (index == 3'd7) begin
                                state <= STOP;
                            end
                            else begin
                                index <= index + 1'b1;
                            end

                        end
                        else begin
                            sample <= sample + 1'b1;
                        end

                    end
                end

                STOP: begin
                    if (clk_en) begin

                        if (sample == 4'd15) begin

                            sample <= 4'd0;
                            state  <= IDLE;

                            if (rx_sync2 == 1'b1) begin
                                data_out <= temp_reg;
                                rdy <= 1'b1;
                            end

                        end
                        else begin
                            sample <= sample + 1'b1;
                        end

                    end
                end

                default: begin
                    state  <= IDLE;
                    sample <= 4'd0;
                end

            endcase
        end
    end

endmodule
