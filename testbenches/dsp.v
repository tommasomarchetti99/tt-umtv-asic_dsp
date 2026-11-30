`timescale 1ns / 1ps

module dsp_tb;

    // -------------------------------------------------------------------------
    // Internal Signals
    // -------------------------------------------------------------------------
    reg        ASIC_clk;
    reg        rst_n;
    
    // Inputs to DUT
    reg        dsp_measuring;
    reg [9:0]  batch_size;
    reg        uart_start;
    
    // Outputs from DUT
    wire       batch_complete;
    wire       uart_busy;
    wire       uart_tx_out;

    // -------------------------------------------------------------------------
    // DUT
    // -------------------------------------------------------------------------
    retention_dsp uut (
        .ASIC_clk(ASIC_clk),
        .rst_n(rst_n),
        .dsp_measuring(dsp_measuring),
        .batch_size(batch_size),
        .uart_start(uart_start),
        .batch_complete(batch_complete),
        .uart_busy(uart_busy),
        .uart_tx_out(uart_tx_out)
    );

    // -------------------------------------------------------------------------
    // CLK
    // -------------------------------------------------------------------------
    initial begin
        ASIC_clk = 1'b0;
        // Toggle every 10 ns to create a 20 ns period
        forever #10 ASIC_clk = ~ASIC_clk;
    end

    initial begin
        $dumpfile("dsp_wave.vcd");
        $dumpvars(0, dsp_tb);

        // initial reset
        rst_n         = 1'b0;
        dsp_measuring = 1'b0;
        batch_size    = 10'd4; // 4 tests
        uart_start    = 1'b0;
        
        #100;
        rst_n = 1'b1;
        
        @(negedge ASIC_clk);

        // ---------------------------------------------------------------------
        // RETENTION BATCH TESTING (4 decays)
        // ---------------------------------------------------------------------
        
        // 1) Retention time = 10 clk cycles (200 ns)
        dsp_measuring = 1'b1;
        repeat(10) @(posedge ASIC_clk); 
        @(negedge ASIC_clk);            
        dsp_measuring = 1'b0;
        
        repeat(5) @(posedge ASIC_clk); // Wait for FSM processing delay

        // 2) Retention time = 30 clk cycles (600 ns) -> expected MAX
        dsp_measuring = 1'b1;
        repeat(30) @(posedge ASIC_clk);
        @(negedge ASIC_clk);
        dsp_measuring = 1'b0;
        
        repeat(5) @(posedge ASIC_clk);

        // 3) Retention time = 4 clk cycles (80 ns) -> expected MIN
        dsp_measuring = 1'b1;
        repeat(4) @(posedge ASIC_clk);
        @(negedge ASIC_clk);
        dsp_measuring = 1'b0;
        
        repeat(5) @(posedge ASIC_clk);

        // 4) Retention time = 14 clk cycles (280 ns)
        dsp_measuring = 1'b1;
        repeat(14) @(posedge ASIC_clk);
        @(negedge ASIC_clk);
        dsp_measuring = 1'b0;

        // ---------------------------------------------------------------------
        // UART SERIALIZATION
        // ---------------------------------------------------------------------
        // Expected Statistics:
        // Total = 10 + 30 + 4 + 14 = 58
        // Max = 30
        // Min = 4
        // Average computation is handled externally.
        
        // Wait for batch_complete propagation
        wait(batch_complete == 1'b1);
        @(negedge ASIC_clk);
        
        // Trigger for UART transmission
        uart_start = 1'b1;
        
        @(negedge ASIC_clk);
        uart_start = 1'b0; 

        // Wait for UART to finish (48 bits @ 115200 baud)
        // 434 clock cycles per bit * 10 bits per byte * 6 bytes = 26,040 clocks
        // 26,040 clocks * 20 ns = ~520,800 ns required for transmission.
        // Wait 1,000,000 ns to safely capture the full payload.
        #1000000; 

        $finish;
    end

endmodule