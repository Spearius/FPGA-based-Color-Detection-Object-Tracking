`timescale 1ns / 1ps

module rgb_test_pattern
    (
        input  logic [23:0] rgb_in,
        input  logic hsync_in,
        input  logic vsync_in,
        input  logic vde_in,

        output logic [23:0] rgb_out,
        output logic hsync_out,
        output logic vsync_out,
        output logic vde_out
    );

    // Force every active video pixel to green
    always_comb begin
        rgb_out = 24'h0000FF;

        hsync_out = hsync_in;
        vsync_out = vsync_in;
        vde_out   = vde_in;
    end

endmodule
