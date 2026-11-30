`timescale 1ns / 1ps

module dsp_dsm_tb();

    reg        ASIC_clk;
    reg        rst_n;

    reg        CS;
    reg        SPI_clk;
    reg        MOSI;
    reg        async_adc_done;
    reg        async_slow_trig;

    wire [3:0] address_out;
    wire       dac_trig_out;
    wire       adc_trig_out;
    wire       enable_slow_out;
    wire       pdm_pin_out;
    wire       uart_pin_out;
    wire [5:0] status_out;

    toplevel_UMTV dut (
        .ASIC_clk(ASIC_clk),
        .rst_n(rst_n),
        .CS(CS),
        .SPI_clk(SPI_clk),
        .MOSI(MOSI),
        .async_adc_done(async_adc_done),
        .async_slow_trig(async_slow_trig),
        .address_out(address_out),
        .dac_trig_out(dac_trig_out),
        .adc_trig_out(adc_trig_out),
        .enable_slow_out(enable_slow_out),
        .pdm_pin_out(pdm_pin_out),
        .uart_pin_out(uart_pin_out),
        .status_out(status_out)
    );

    always #10 ASIC_clk = ~ASIC_clk;

    task send_spi_packet;
        input [1:0] op_mode;
        input [3:0] addr;
        input [8:0] payload;
        reg [14:0]  raw_payload;
        reg         calc_parity;
        integer     i;
        reg [15:0]  full_packet;
        begin
            raw_payload = {op_mode, addr, payload};
            calc_parity = ^raw_payload;
            full_packet = {calc_parity, raw_payload};

            CS = 1'b0;
            #100;

            for (i = 15; i >= 0; i = i - 1) begin
                MOSI = full_packet[i];
                #50;
                SPI_clk = 1'b1;
                #100;
                SPI_clk = 1'b0;
                #50;
            end
            
            #100;
            CS = 1'b1;
        end
    endtask

    initial begin
        $dumpfile("dsp_dsm_tb.vcd");
        $dumpvars(0, dsp_dsm_tb);

        ASIC_clk        = 0;
        rst_n           = 0;
        CS              = 1;
        SPI_clk         = 0;
        MOSI            = 0;
        async_adc_done  = 0;
        async_slow_trig = 0;

        #100 rst_n = 1;
        #100;

        // Mode 11: configuration only
        // sets DSM to 128 (50% duty cycle)
        send_spi_packet(2'b11, 4'b0001, 9'd128);
        #400;

        // Mode 10 : DSP batch measurement loop
        send_spi_packet(2'b10, 4'b0010, 9'd4);
        #400;

        repeat (4) begin
            #300;
            async_adc_done = 1'b1;
            #50;
            async_adc_done = 1'b0;
        end

        // Wait for 48-bit UART serialization @ 115200 baud
        #1000000;

        $finish;
    end

endmodule