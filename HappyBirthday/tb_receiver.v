`timescale 1ns / 1ps

module tb_receiver;

    localparam [8:0] PAT        = 9'b100001111;
    localparam integer WIN_CYCS = 20;

    reg        i_clk;
    reg        i_rst;
    reg        i_rx_en;
    reg        i_rx_bit;
    wire [9:0] o_hit_count_bin;
    wire       o_hit_count_valid;

    receiver #(
        .BIRTHDAY_PATTERN (PAT),
        .SEC_CYCLES       (WIN_CYCS),
        .CNT_WIDTH        (10)
    ) dut (
        .i_clk             (i_clk),
        .i_rst             (i_rst),
        .i_rx_en           (i_rx_en),
        .i_rx_bit          (i_rx_bit),
        .o_hit_count_bin   (o_hit_count_bin),
        .o_hit_count_valid (o_hit_count_valid)
    );

    initial i_clk = 1'b0;
    always #50000 i_clk = ~i_clk;

    // 17-bit overlapping sequence (LSB-first):
    // 111100001 followed by 11100001 (shares middle '1') -> 2 matches
    reg [0:16] overlap_seq = 17'b111100001_11100001;
    integer i;
    integer errors;

    initial begin
        $dumpfile("tb_receiver.vcd");
        $dumpvars(0, tb_receiver);

        errors   = 0;
        i_rst    = 1'b1;
        i_rx_en  = 1'b0;
        i_rx_bit = 1'b0;

        repeat (2) @(posedge i_clk);
        i_rst = 1'b0;

        // Drive 17 overlapping bits
        i_rx_en = 1'b1;
        for (i = 0; i < 17; i = i + 1) begin
            i_rx_bit = overlap_seq[i];
            @(posedge i_clk);
        end

        // Remaining 3 cycles in 20-cycle window with zeros
        i_rx_bit = 1'b0;
        repeat (3) @(posedge i_clk);
        #1;

        if (o_hit_count_valid !== 1'b1) begin
            $display("FAIL: o_hit_count_valid not asserted at end of window.");
            errors = errors + 1;
        end
        if (o_hit_count_bin !== 10'd2) begin
            $display("FAIL: Expected 2 overlapping hits, got %0d.", o_hit_count_bin);
            errors = errors + 1;
        end else begin
            $display("PASS: Detected 2 overlapping hits correctly.");
        end

        // Next cycle valid pulse must clear
        @(posedge i_clk);
        #1;
        if (o_hit_count_valid !== 1'b0) begin
            $display("FAIL: o_hit_count_valid did not deassert.");
            errors = errors + 1;
        end

        if (errors == 0)
            $display("ALL RECEIVER TESTS PASSED.");
        else
            $display("RECEIVER TESTS FAILED with %0d error(s).", errors);

        $finish;
    end

endmodule