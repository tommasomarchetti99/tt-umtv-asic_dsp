`timescale 1ns / 1ps

module dsm_tb;

    // -------------------------------------------------------------------------
    // Internal Signals
    // -------------------------------------------------------------------------
    reg        ASIC_clk;
    reg        rst_n;
    reg        dsm_enable;
    reg  [7:0] target_voltage;
    wire       pdm_out;

    // -------------------------------------------------------------------------
    // DUT
    // -------------------------------------------------------------------------
    delta_sigma_modulator uut (
        .ASIC_clk(ASIC_clk),
        .rst_n(rst_n),
        .dsm_enable(dsm_enable),
        .target_voltage(target_voltage),
        .pdm_out(pdm_out)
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

        $dumpfile("dsm_wave.vcd");
        $dumpvars(0, dsm_tb);

        //initial reset
        rst_n          = 1'b0;
        dsm_enable     = 1'b0;
        target_voltage = 8'd0;
        #100;
        rst_n = 1'b1;
        #20;

        // minimim voltage test (0V analogue equivalent)
        // expected result: pdm_out remains 1'b0
        dsm_enable     = 1'b1;
        target_voltage = 8'd0;
        #200; // Run for 10 clock cycles

        // middle voltage test (50% duty cycle)
        // expected result: 25MHz clk behaviour
        target_voltage = 8'd128;
        #200; // Run for 10 clock cycles

        // quarter voltage test (25% duty cycle)
        // expected result: 12.5MHz clk behaviour
        target_voltage = 8'd64;
        #200;

        // maximum voltage test (100% duty cycle)
        // expected result: pdm_out stays 1'b1, switching to 0 only once every 256 cycles
        target_voltage = 8'd255;
        #5200; // Run for > 256 clock cycles to capture switching

        // 5. disable test
        // expected result: accumulator clears and pdm_out resets to 0
        dsm_enable     = 1'b0;
        #100;

        $finish;
    end

endmodule