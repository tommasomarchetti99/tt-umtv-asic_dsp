`timescale 1ns / 1ps

module fsm_ret_tb();

    reg        ASIC_clk;
    reg        rst_n;

    // Simulated 16-bit SPI word
    reg [15:0] data_word_16b;
    reg [3:0]  address;
    reg [8:0]  pulse_width;

    // Inputs to FSM
    reg        WE;
    reg        parity_error;
    reg [1:0]  mode;
    reg        fixed_trig;
    reg        fast_trig;
    reg        slow_trig;
    reg        adc_done;
    reg        batch_complete;
    reg        uart_busy;

    // Outputs from FSM
    wire       enable_fixed;
    wire       enable_fast;
    wire       enable_slow;
    wire [3:0] current_state;
    wire       dac_trig;
    wire       adc_trig;
    wire       dsm_enable;
    wire       dsp_measuring;
    wire       uart_start;

    // (DUT)
    fsm dut (
        .ASIC_clk(ASIC_clk),
        .rst_n(rst_n),
        .WE(WE),
        .parity_error(parity_error),
        .mode(mode),
        .fixed_trig(fixed_trig),
        .fast_trig(fast_trig),
        .slow_trig(slow_trig),
        .adc_done(adc_done),
        .batch_complete(batch_complete),
        .uart_busy(uart_busy),
        .enable_fixed(enable_fixed),
        .enable_fast(enable_fast),
        .enable_slow(enable_slow),
        .current_state(current_state),
        .dac_trig(dac_trig),
        .adc_trig(adc_trig),
        .dsm_enable(dsm_enable),
        .dsp_measuring(dsp_measuring),
        .uart_start(uart_start)
    );

    // 50 MHz clk
    always #10 ASIC_clk = ~ASIC_clk;

    // -------------------------------------------------------------------------
    // Helper Tasks
    // -------------------------------------------------------------------------
    task receive_and_decode_word;
        input [1:0] op_mode;
        input [3:0] addr;
        input [8:0] pw;
        reg [14:0]  payload;
        reg         calc_parity;
        begin
            payload     = {op_mode, addr, pw};
            calc_parity = ^payload;

            // SIPO outputs WE = 1 after receiving 16 bit word
            @(posedge ASIC_clk);
            data_word_16b <= {calc_parity, payload};
            WE            <= 1'b1;

            // Next clock edge: FSM enters S_SETUP, Hold Register latches data
            @(posedge ASIC_clk);
            WE            <= 1'b0;
            mode          <= op_mode;
            address       <= addr;
            pulse_width   <= pw;
            parity_error  <= 1'b0;
        end
    endtask

    task run_fixed_timer;
        begin
            wait(enable_fixed == 1'b1);
            repeat(5) @(posedge ASIC_clk);
            fixed_trig <= 1'b1;
            @(posedge ASIC_clk);
            fixed_trig <= 1'b0;
        end
    endtask

    task run_fast_timer;
        begin
            wait(enable_fast == 1'b1);
            repeat(pulse_width) @(posedge ASIC_clk);
            fast_trig <= 1'b1;
            @(posedge ASIC_clk);
            fast_trig <= 1'b0;
        end
    endtask

    task run_adc_conversion;
        begin
            wait(adc_trig == 1'b1);
            repeat(4) @(posedge ASIC_clk); // 80ns ADC conversion time
            adc_done <= 1'b1;
            @(posedge ASIC_clk);
            adc_done <= 1'b0;
        end
    endtask

    // -------------------------------------------------------------------------
    // Retention simulation
    // -------------------------------------------------------------------------
    initial begin
        $dumpfile("fsm_retention_tb.vcd");
        $dumpvars(0, fsm_ret_tb);

        ASIC_clk       = 0;
        rst_n          = 0;
        data_word_16b  = 16'd0;
        address        = 4'd0;
        pulse_width    = 9'd0;
        WE             = 0;
        parity_error   = 0;
        mode           = 2'b00;
        fixed_trig     = 0;
        fast_trig      = 0;
        slow_trig      = 0;
        adc_done       = 0;
        batch_complete = 0;
        uart_busy      = 0;

        // initial reset
        #50 rst_n = 1;
        #50;

        // valid Retention packet: Mode = 1, Addr = 4'b0101, PW = 8 (160ns)
        receive_and_decode_word(2'b01, 4'b0101, 9'd8);

        // 3) LOADING state
        run_fixed_timer();

        // 4b) ACTIVE START RETENTION state
        run_fast_timer();

        // 5b) HOLD RETENTION state (scaled in time for waveform view)
        wait(enable_slow == 1'b1);
        #1000;
        @(posedge ASIC_clk);
        slow_trig <= 1'b1;
        @(posedge ASIC_clk);
        slow_trig <= 1'b0;

        // 6b) ACTIVE READ RETENTION state
        run_fast_timer();

        // 7b) HOLD READ RETENTION state
        run_adc_conversion();

        // 8) UNLOADING state
        run_fixed_timer();

        #100;
        $finish;
    end

endmodule