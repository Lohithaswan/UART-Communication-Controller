
module uart_top_tb;

    reg clk, rst;
    reg [7:0] data_in;
    reg wr_enb;
    reg rdy_clr;

    wire rdy, busy;
    wire [7:0] data_out;

    uart_top dut (
        .clk(clk),
        .data_in(data_in),
        .wr_enb(wr_enb),
        .rst(rst),
        .rdy_clr(rdy_clr),
        .rdy(rdy),
        .busy(busy),
        .data_out(data_out)
    );

    // Clock generation: 50 MHz
    initial begin
        clk = 1'b0;
        forever #10 clk = ~clk;
    end

    // Reset and initial values
    initial begin
        rst = 1'b1;
        data_in = 8'd0;
        wr_enb = 1'b0;
        rdy_clr = 1'b0;

        repeat (5) @(negedge clk);
        rst = 1'b0;
    end

    // Send one byte
    task send_byte(input [7:0] din);
        begin
            @(negedge clk);
            data_in = din;
            wr_enb = 1'b1;

            @(negedge clk);
            wr_enb = 1'b0;
        end
    endtask

    // Clear ready flag
    task clear_rdy;
        begin
            @(negedge clk);
            rdy_clr = 1'b1;

            @(negedge clk);
            rdy_clr = 1'b0;
        end
    endtask

    // Main test sequence
    initial begin

        @(negedge rst);

        send_byte(8'h41);

        wait (rdy == 1'b1);

        $display("Received data: %h", data_out);

        if (data_out == 8'h41)
            $display("TEST 1 PASSED");
        else
            $display("TEST 1 FAILED");

        clear_rdy();

        send_byte(8'h55);

        wait (rdy == 1'b1);

        $display("Received data: %h", data_out);

        if (data_out == 8'h55)
            $display("TEST 2 PASSED");
        else
            $display("TEST 2 FAILED");

        clear_rdy();

        #100;
        $finish;
    end

    // Simulation timeout
    initial begin
        #20000000;
        $display("ERROR: Simulation timed out!");
        $finish;
    end

    // Waveform generation
    initial begin
        $dumpfile("wave/uart_wave.vcd");
        $dumpvars(0, uart_top_tb);
    end

endmodule
