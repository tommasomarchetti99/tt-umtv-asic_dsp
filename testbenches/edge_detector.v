`timescale 1ns / 1ps

module edge_detector_tb();

    // Testbench Signals
    reg  ASIC_clk;
    reg  rst_n;
    reg  sync_SPI_clk;
    wire SPI_clk_rise;

    // DUT (Device Under Test)
    edge_detector dut (
        .ASIC_clk(ASIC_clk),
        .rst_n(rst_n),
        .sync_SPI_clk(sync_SPI_clk),
        .SPI_clk_rise(SPI_clk_rise)
    );

    // 50 MHz clk (t = 20ns)
    always #10 ASIC_clk = ~ASIC_clk;

    initial begin
        // vulkos waveform output
        $dumpfile("edge_detector_tb.vcd");
        $dumpvars(0, edge_detector_tb);

        ASIC_clk     = 0;
        rst_n        = 0;
        sync_SPI_clk = 0;

        // reset button held for 50 ns
        #50 rst_n = 1;
        #50;

        // =========================================================
        // TEST 1: 1Mhz to 4 Mhz ext. microctrl. speed test
        // =========================================================
        @(posedge ASIC_clk); #1; // simulated flip-flop delay from CDC
        sync_SPI_clk = 1;
        
        // Wait 200ns = 10 ASIC clk cycles
        #200; 
        
        @(posedge ASIC_clk); #1;
        sync_SPI_clk = 0;
        
        #100;

        // =========================================================
        // TEST 2: Long signal paused on high
        // =========================================================
        @(posedge ASIC_clk); #1;
        sync_SPI_clk = 1;
        
        // Wait 1000ns = 50 ASIC clk cycles
        #1000; 
        
        @(posedge ASIC_clk); #1;
        sync_SPI_clk = 0;
        
        #100;

        // =========================================================
        // TEST 3: Fastest possible SPI signal
        // 1 for single clk cycle
        // =========================================================
        @(posedge ASIC_clk); #1;
        sync_SPI_clk = 1;
        
        // Wait one cycle
        @(posedge ASIC_clk); #1;
        sync_SPI_clk = 0;

        #100;

        // =========================================================
        // TEST 4: Hardware Reset Mid-Pulse
        // =========================================================
        @(posedge ASIC_clk); #1;
        sync_SPI_clk = 1;
        
        #45; 
        rst_n = 0; // press reset
        #50;
        rst_n = 1; // release reset
        
        sync_SPI_clk = 0;
        #100;

        $finish;
    end

endmodule
