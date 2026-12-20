`timescale 1ns / 1ps

module bin_to_bcd #(
    parameter integer BIN_WIDTH = 10,
    parameter integer NUM_DIG   = 3
) (
    input  wire [BIN_WIDTH-1:0] i_bin,
    output reg  [NUM_DIG*4-1:0] o_bcd
);

    integer i, j;

    always @(*) begin
        o_bcd = {NUM_DIG*4{1'b0}};
        for (i = BIN_WIDTH - 1; i >= 0; i = i - 1) begin
            for (j = 0; j < NUM_DIG; j = j + 1) begin
                if (o_bcd[j*4 +: 4] >= 4'd5)
                    o_bcd[j*4 +: 4] = o_bcd[j*4 +: 4] + 4'd3;
            end
            o_bcd = {o_bcd[NUM_DIG*4-2:0], i_bin[i]};
        end
    end

endmodule