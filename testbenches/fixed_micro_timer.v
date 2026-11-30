`timescale 1ns / 1ps

module fixed_micro_timer_tb();

    reg  ASIC_clk;
    reg  rst_n;
    reg  enable_fixed;
    wire fixed_trig;

    // DUT (default delay cycle = 5)
    fixed_micro_timer dut (
        .ASIC_clk(ASIC_clk),
        .rst_n(rst_n),
        .enable_fixed(enable_fixed),
        .fixed_trig(fixed_trig)
    );

    // 50 MHz clk
    always #10 ASIC_clk = ~ASIC_clk;

    initial begin
        $dumpfile("fixed_micro_timer_tb.vcd");
        $dumpvars(0, fixed_micro_timer_tb);

        ASIC_clk     = 0;
        rst_n        = 0;
        enable_fixed = 0;

        // initial reset
        #50 rst_n = 1;
        #50;

        // =========================================================
        // TEST 1: standard delay
        // =========================================================
        @(posedge ASIC_clk);
        enable_fixed = 1; // FSM loading state
        
        // hardware signal
        wait(fixed_trig == 1'b1);
        
        // FSM leaves loading state
        @(posedge ASIC_clk);
        enable_fixed = 0; 
        
        #60;
        // =========================================================
        // TEST 2: FSM interrupt
        // =========================================================
        @(posedge ASIC_clk);
        enable_fixed = 1; // FSM loading state
        
        // 2 clk cycles instead of standard 5
        @(posedge ASIC_clk);
        @(posedge ASIC_clk);
        
        // enable early
        enable_fixed = 0;
        
        #100;

        $finish;
    end

endmodule