`timescale 1ns / 1ps

module seven_seg_decoder (
    input  wire [3:0] i_bcd,
    output reg  [6:0] o_seg  // {g, f, e, d, c, b, a}, active-high
);

    always @(*) begin
        case (i_bcd)
            4'd0:    o_seg = 7'b0111111;
            4'd1:    o_seg = 7'b0000110;
            4'd2:    o_seg = 7'b1011011;
            4'd3:    o_seg = 7'b1001111;
            4'd4:    o_seg = 7'b1100110;
            4'd5:    o_seg = 7'b1101101;
            4'd6:    o_seg = 7'b1111101;
            4'd7:    o_seg = 7'b0000111;
            4'd8:    o_seg = 7'b1111111;
            4'd9:    o_seg = 7'b1101111;
            default: o_seg = 7'b0000000; // Blank
        endcase
    end

endmodule