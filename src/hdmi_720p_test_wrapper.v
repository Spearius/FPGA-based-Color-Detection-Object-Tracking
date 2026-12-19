`timescale 1ns / 1ps

module hdmi_720p_test_wrapper
    (
        input  wire pixel_clk,
        input  wire rst,

        output wire [23:0] rgb_out,
        output wire hsync_out,
        output wire vsync_out,
        output wire vde_out
    );

    hdmi_720p_test uut
        (
            .pixel_clk(pixel_clk),
            .rst(rst),
            .rgb_out(rgb_out),
            .hsync_out(hsync_out),
            .vsync_out(vsync_out),
            .vde_out(vde_out)
        );

endmodule
