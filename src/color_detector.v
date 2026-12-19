`timescale 1ns / 1ps

module color_detector
    (
        input wire [23:0] pixel_in,
        input wire vde_in,
        input wire [2:0] color_sel,

        output wire red_detected,
        output wire green_detected,
        output wire blue_detected,
        output wire [23:0] pixel_out
    );

    wire [7:0] red;
    wire [7:0] green;
    wire [7:0] blue;

    // Extract color channels
    assign red = pixel_in[23:16];
    assign blue = pixel_in[15:8];
    assign green = pixel_in[7:0];

    // Red color detection
    assign red_detected = vde_in && color_sel[0] && (red >= 8'd150) && (green <= 8'd80) && (blue  <= 8'd80);

    // Green color detection
    assign green_detected = vde_in && color_sel[1] && (green >= 8'd150) && (red <= 8'd80) && (blue  <= 8'd80);

    // Blue color detection
    assign blue_detected = vde_in && color_sel[2] && (blue >= 8'd150) && (red <= 8'd80) && (green <= 8'd80);

    // Generate combined detection mask
    assign pixel_out = (red_detected || green_detected || blue_detected) ? 24'hFFFFFF : 24'h000000;

endmodule
