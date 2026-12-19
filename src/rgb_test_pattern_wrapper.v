`timescale 1ns / 1ps

module rgb_test_pattern_wrapper
    (
        input  wire [23:0] rgb_in,
        input  wire hsync_in,
        input  wire vsync_in,
        input  wire vde_in,

        output wire [23:0] rgb_out,
        output wire hsync_out,
        output wire vsync_out,
        output wire vde_out
    );

    rgb_test_pattern uut
    (
        .rgb_in(rgb_in),
        .hsync_in(hsync_in),
        .vsync_in(vsync_in),
        .vde_in(vde_in),

        .rgb_out(rgb_out),
        .hsync_out(hsync_out),
        .vsync_out(vsync_out),
        .vde_out(vde_out)
    );

endmodule
