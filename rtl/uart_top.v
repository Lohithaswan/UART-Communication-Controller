
module uart_top (
    input wire clk,
    input wire [7:0] data_in,
    input wire wr_enb,
    input wire rst,
    input wire rdy_clr,
    output wire rdy,
    output wire busy,
    output wire [7:0] data_out
);

    wire rx_clk_en;
    wire tx_clk_en;
    wire tx_temp;

    baud_rate_generator baud_inst (
        .clk(clk),
        .rst(rst),
        .tx_enb(tx_clk_en),
        .rx_enb(rx_clk_en)
    );

    uart_tx tx_inst (
        .clk(clk),
        .wr_enb(wr_enb),
        .enb(tx_clk_en),
        .rst(rst),
        .data_in(data_in),
        .tx(tx_temp),
        .busy(busy)
    );

    uart_rx rx_inst (
        .clk(clk),
        .rx(tx_temp),
        .rst(rst),
        .rdy_cr(rdy_clr),
        .clk_en(rx_clk_en),
        .data_out(data_out),
        .rdy(rdy)
    );

endmodule
