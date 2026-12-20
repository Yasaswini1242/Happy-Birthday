`timescale 1ns / 1ps

module receiver #(
    parameter [8:0] BIRTHDAY_PATTERN = 9'b100001111, // August (1000) + 15 (01111)
    parameter integer SEC_CYCLES     = 10000,        // 1 s @ 10 kHz clock
    parameter integer CNT_WIDTH      = 10            // Supports up to 1023 hits/sec
) (
    input  wire                 i_clk,
    input  wire                 i_rst,
    input  wire                 i_rx_en,           // High when incoming bit is valid
    input  wire                 i_rx_bit,          // Serial input (LSB-first)
    output reg  [CNT_WIDTH-1:0] o_hit_count_bin,   // Latched binary hit count
    output reg                  o_hit_count_valid  // 1-cycle pulse on 1 s update
);

    reg [8:0]           shift_reg;
    reg [3:0]           bits_seen;  // Saturates at 9 to prevent false startup match
    reg [CNT_WIDTH-1:0] hit_cnt;
    reg [15:0]          sec_cnt;

    wire [8:0] next_shift_reg = {i_rx_bit, shift_reg[8:1]}; // Right shift for LSB-first
    wire       match_now      = i_rx_en && (bits_seen >= 4'd8) && (next_shift_reg == BIRTHDAY_PATTERN);

    always @(posedge i_clk) begin
        if (i_rst) begin
            shift_reg         <= 9'd0;
            bits_seen         <= 4'd0;
            hit_cnt           <= {CNT_WIDTH{1'b0}};
            sec_cnt           <= 16'd0;
            o_hit_count_bin   <= {CNT_WIDTH{1'b0}};
            o_hit_count_valid <= 1'b0;
        end else begin
            // Update shift register only when a valid serial bit arrives
            if (i_rx_en) begin
                shift_reg <= next_shift_reg;
                if (bits_seen < 4'd9)
                    bits_seen <= bits_seen + 4'd1;
            end

            // 1-second display latch & hit counter reset
            if (sec_cnt == SEC_CYCLES - 1) begin
                o_hit_count_bin   <= hit_cnt + (match_now ? {{(CNT_WIDTH-1){1'b0}}, 1'b1} : {CNT_WIDTH{1'b0}});
                hit_cnt           <= {CNT_WIDTH{1'b0}};
                sec_cnt           <= 16'd0;
                o_hit_count_valid <= 1'b1;
            end else begin
                if (match_now)
                    hit_cnt <= hit_cnt + {{(CNT_WIDTH-1){1'b0}}, 1'b1};
                sec_cnt           <= sec_cnt + 16'd1;
                o_hit_count_valid <= 1'b0;
            end
        end
    end

endmodule