`timescale 1ns / 1ps

module tb_happy_birthday_top;

    localparam [8:0] PAT       = 9'b100001111; // August 15
    localparam integer NUM_DIG = 3;
    localparam integer SEC_CYC = 10000;        // 1 s @ 10 kHz

    reg                  i_clk;
    reg                  i_rst;
    reg                  i_tx_ena_n;
    wire [NUM_DIG*7-1:0] o_hit_count;
    wire                 o_hit_count_valid;

    happy_birthday_top #(
        .BIRTHDAY_PATTERN (PAT),
        .SEC_CYCLES       (SEC_CYC),
        .NUM_DIG          (NUM_DIG),
        .CNT_WIDTH        (10)
    ) dut (
        .i_clk             (i_clk),
        .i_rst             (i_rst),
        .i_tx_ena_n        (i_tx_ena_n),
        .o_hit_count       (o_hit_count),
        .o_hit_count_valid (o_hit_count_valid)
    );

    // 10 kHz clock => 100 us period
    initial i_clk = 1'b0;
    always #50000 i_clk = ~i_clk;

    // Helper: decode active-high 7-seg back to decimal digit
    function [3:0] seg_to_digit;
        input [6:0] seg;
        begin
            case (seg)
                7'b0111111: seg_to_digit = 4'd0;
                7'b0000110: seg_to_digit = 4'd1;
                7'b1011011: seg_to_digit = 4'd2;
                7'b1001111: seg_to_digit = 4'd3;
                7'b1100110: seg_to_digit = 4'd4;
                7'b1101101: seg_to_digit = 4'd5;
                7'b1111101: seg_to_digit = 4'd6;
                7'b0000111: seg_to_digit = 4'd7;
                7'b1111111: seg_to_digit = 4'd8;
                7'b1101111: seg_to_digit = 4'd9;
                default:    seg_to_digit = 4'd15; // Invalid
            endcase
        end
    endfunction

    integer decoded_val;
    integer window_num;
    integer expected [0:1];
    integer errors;

    initial begin
        $dumpfile("tb_happy_birthday_top.vcd");
        $dumpvars(0, tb_happy_birthday_top);

        expected[0] = 19; // Exact golden count for 9'b100001111 in cycles 0..9999
        expected[1] = 18; // Exact golden count in cycles 10000..19999
        window_num  = 0;
        errors      = 0;

        i_rst      = 1'b1;
        i_tx_ena_n = 1'b1;

        repeat (3) @(posedge i_clk);
        i_rst      = 1'b0;
        i_tx_ena_n = 1'b0;

        // Run for 2 full 1-second windows (20,000 cycles) + margin
        repeat (2 * SEC_CYC + 5) begin
            @(posedge i_clk);
            #1;
            if (o_hit_count_valid) begin
                decoded_val = seg_to_digit(o_hit_count[20:14]) * 100 +
                              seg_to_digit(o_hit_count[13:7])  * 10  +
                              seg_to_digit(o_hit_count[6:0]);
                if (decoded_val !== expected[window_num]) begin
                    $display("FAIL [Window %0d]: 7-seg decoded=%0d, expected=%0d",
                             window_num + 1, decoded_val, expected[window_num]);
                    errors = errors + 1;
                end else begin
                    $display("PASS [Window %0d]: 7-seg decoded=%03d (matches expected %03d)",
                             window_num + 1, decoded_val, expected[window_num]);
                end
                window_num = window_num + 1;
            end
        end

        if (window_num != 2) begin
            $display("FAIL: Expected 2 valid updates, got %0d.", window_num);
            errors = errors + 1;
        end

        if (errors == 0)
            $display("ALL TOP-LEVEL TESTS PASSED.");
        else
            $display("TOP-LEVEL TESTS FAILED with %0d error(s).", errors);

        $finish;
    end

endmodule