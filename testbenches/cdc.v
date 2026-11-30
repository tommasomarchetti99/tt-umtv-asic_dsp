`timescale 1ns / 1ps

module cdc_tb();

    // signals declaration
    reg  ASIC_clk;
    reg  rst_n;
    reg  CS;
    reg  SPI_clk;
    reg  MOSI;
    
    wire sync_CS;
    wire sync_SPI_clk;
    wire sync_MOSI;

    // Device Under Test (DUT) 
    cdc dut (
        .ASIC_clk(ASIC_clk),
        .rst_n(rst_n),
        .CS(CS),
        .SPI_clk(SPI_clk),
        .MOSI(MOSI),
        .sync_CS(sync_CS),
        .sync_SPI_clk(sync_SPI_clk),
        .sync_MOSI(sync_MOSI)
    );

    // 3. 50 MHz Clock (t = 20ns)
    always #10 ASIC_clk = ~ASIC_clk; // wait for 10ns then invert the clock signal

    initial begin
        // vulkos waveform data external commands: save data to waveform files
        $dumpfile("cdc_tb.vcd");
        $dumpvars(0, cdc_tb);

        // Initialize all inputs
        ASIC_clk = 0;
        rst_n    = 0;
        CS       = 1; // CS active low, idle = 1
        SPI_clk  = 0;
        MOSI     = 0;

        // reset button held for 50ns
        #50 rst_n = 1;
        #50;

        // -----------------------------------------------------------
        // TEST 1: Asynchronous MOSI input
        // -----------------------------------------------------------
        #33; //random wait time to receive data from input (misaligned with 50 MHz clock)
        CS      = 0;  // ext. microcontrl. selects CS active low
        MOSI    = 1;  // signal through data line
        
        // Wait to observe the 2-stage flip-flop delay
        #100;

        // -----------------------------------------------------------
        // TEST 2: Asynchronous SPI clk input
        // -----------------------------------------------------------
        #27;
        SPI_clk = 1;  
        #40;
        SPI_clk = 0;

        #100;
        $finish;
    end

endmodule