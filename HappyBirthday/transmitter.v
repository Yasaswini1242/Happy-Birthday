`timescale 1ns / 1ps

module transmitter (
    input  wire       i_clk,      // 10 kHz system clock
    input  wire       i_rst,      // Active-high synchronous reset
    input  wire       i_tx_ena_n, // Active-low transmit enable
    output wire       o_tx_bit,   // Serial output (LSB-first)
    output wire       o_tx_valid, // High while transmitting a valid bit
    output reg        o_tx_done   // 1-cycle pulse after 10 bits are sent
);

    reg [9:0] gen_count;          // 10-bit data generator (0 to 1023)
    reg [3:0] bit_idx;            // Bit position counter (0 to 9)

    assign o_tx_valid = (~i_rst) && (~i_tx_ena_n);
    assign o_tx_bit   = gen_count[bit_idx]; // LSB-first serialization

    always @(posedge i_clk) begin
        if (i_rst) begin
            gen_count <= 10'd0;
            bit_idx   <= 4'd0;
            o_tx_done <= 1'b0;
        end else if (~i_tx_ena_n) begin
            if (bit_idx == 4'd9) begin
                bit_idx   <= 4'd0;
                gen_count <= gen_count + 10'd1; // Advance only after full 10-bit frame
                o_tx_done <= 1'b1;
            end else begin
                bit_idx   <= bit_idx + 4'd1;
                o_tx_done <= 1'b0;
            end
        end else begin
            o_tx_done <= 1'b0; // Hold state when paused
        end
    end

endmodule