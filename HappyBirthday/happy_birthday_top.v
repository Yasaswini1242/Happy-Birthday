`timescale 1ns / 1ps

module happy_birthday_top #(
    parameter [8:0] BIRTHDAY_PATTERN = 9'b100001111, // August (4'b1000) + 15 (5'b01111)
    parameter integer SEC_CYCLES     = 10000,        // 1 s @ 10 kHz
    parameter integer NUM_DIG        = 3,            // 3 seven-seg digits (000..999)
    parameter integer CNT_WIDTH      = 10
) (
    input  wire                 i_clk,
    input  wire                 i_rst,
    input  wire                 i_tx_ena_n,
    output wire [NUM_DIG*7-1:0] o_hit_count,       // [6:0]=ones, [13:7]=tens, [20:14]=hundreds
    output wire                 o_hit_count_valid
);

    wire                 tx_bit;
    wire                 tx_valid;
    wire                 tx_done;
    wire [CNT_WIDTH-1:0] hit_count_bin;
    wire [NUM_DIG*4-1:0] hit_count_bcd;

    transmitter u_tx (
        .i_clk      (i_clk),
        .i_rst      (i_rst),
        .i_tx_ena_n (i_tx_ena_n),
        .o_tx_bit   (tx_bit),
        .o_tx_valid (tx_valid),
        .o_tx_done  (tx_done)
    );

    receiver #(
        .BIRTHDAY_PATTERN (BIRTHDAY_PATTERN),
        .SEC_CYCLES       (SEC_CYCLES),
        .CNT_WIDTH        (CNT_WIDTH)
    ) u_rx (
        .i_clk             (i_clk),
        .i_rst             (i_rst),
        .i_rx_en           (tx_valid),
        .i_rx_bit          (tx_bit),
        .o_hit_count_bin   (hit_count_bin),
        .o_hit_count_valid (o_hit_count_valid)
    );

    bin_to_bcd #(
        .BIN_WIDTH (CNT_WIDTH),
        .NUM_DIG   (NUM_DIG)
    ) u_b2b (
        .i_bin (hit_count_bin),
        .o_bcd (hit_count_bcd)
    );

    genvar d;
    generate
        for (d = 0; d < NUM_DIG; d = d + 1) begin : gen_7seg
            seven_seg_decoder u_seg (
                .i_bcd (hit_count_bcd[d*4 +: 4]),
                .o_seg (o_hit_count[d*7 +: 7])
            );
        end
    endgenerate

endmodule