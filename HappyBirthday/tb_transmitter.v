`timescale 1ns / 1ps

module tb_transmitter;

    reg  i_clk;
    reg  i_rst;
    reg  i_tx_ena_n;
    wire o_tx_bit;
    wire o_tx_valid;
    wire o_tx_done;

    transmitter dut (
        .i_clk      (i_clk),
        .i_rst      (i_rst),
        .i_tx_ena_n (i_tx_ena_n),
        .o_tx_bit   (o_tx_bit),
        .o_tx_valid (o_tx_valid),
        .o_tx_done  (o_tx_done)
    );

    // 10 kHz clock => 100 us period (100,000 ns)
    initial i_clk = 1'b0;
    always #50000 i_clk = ~i_clk;

    integer w, b;
    reg [9:0] rx_word;
    integer errors;

    initial begin
        $dumpfile("tb_transmitter.vcd");
        $dumpvars(0, tb_transmitter);

        errors     = 0;
        i_rst      = 1'b1;
        i_tx_ena_n = 1'b1;

        repeat (2) @(posedge i_clk);
        i_rst      = 1'b0;
        i_tx_ena_n = 1'b0;

        // Verify first 6 words (0..5) transmitted LSB-first
        for (w = 0; w < 6; w = w + 1) begin
            rx_word = 10'd0;
            for (b = 0; b < 10; b = b + 1) begin
                #1; // Sample combinational o_tx_bit before next edge
                rx_word[b] = o_tx_bit;
                @(posedge i_clk);
                if (b < 9 && o_tx_done !== 1'b0) begin
                    $display("FAIL: Early tx_done at word=%0d bit=%0d", w, b);
                    errors = errors + 1;
                end
                if (b == 9 && o_tx_done !== 1'b1) begin
                    $display("FAIL: Missing tx_done at end of word=%0d", w);
                    errors = errors + 1;
                end
            end
            if (rx_word !== w[9:0]) begin
                $display("FAIL: Expected word=%0d, got=%0d", w, rx_word);
                errors = errors + 1;
            end else begin
                $display("PASS: Word %0d transmitted correctly (LSB-first).", w);
            end

            // Test pause/resume between words 2 and 3
            if (w == 2) begin
                i_tx_ena_n = 1'b1;
                repeat (4) @(posedge i_clk);
                if (o_tx_valid !== 1'b0) begin
                    $display("FAIL: o_tx_valid should be 0 when paused.");
                    errors = errors + 1;
                end
                i_tx_ena_n = 1'b0;
            end
        end

        if (errors == 0)
            $display("ALL TRANSMITTER TESTS PASSED.");
        else
            $display("TRANSMITTER TESTS FAILED with %0d error(s).", errors);

        $finish;
    end

endmodule