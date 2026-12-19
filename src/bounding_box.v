`timescale 1ns / 1ps

module bounding_box
    (
        input wire [23:0] pixel_in,
        input wire vde_in,
        input wire object_valid,
        input wire box_enable,
        input wire [23:0] box_color,
        input wire [10:0] x_coord,
        input wire [9:0] y_coord,
        input wire [10:0] x_min,
        input wire [10:0] x_max,
        input wire [9:0] y_min,
        input wire [9:0] y_max,

        output wire box_detected,
        output wire [23:0] pixel_out
    );

    wire inside_x;
    wire inside_y;
    wire outer_x;
    wire outer_y;

    // Check if current pixel is within object boundaries
    assign inside_x = (x_coord >= x_min) && (x_coord <= x_max);
    assign inside_y = (y_coord >= y_min) && (y_coord <= y_max);

    // Extend horizontal boundaries by three pixels
    assign outer_x = (({1'b0, x_coord} + 12'd3) >= {1'b0, x_min}) && ({1'b0, x_coord} <= ({1'b0, x_max} + 12'd3));

    // Extend vertical boundaries by three pixels
    assign outer_y = (({1'b0, y_coord} + 11'd3) >= {1'b0, y_min}) && ({1'b0, y_coord} <= ({1'b0, y_max} + 11'd3));

    // Detect bounding box pixels
    assign box_detected = vde_in && object_valid && box_enable && outer_x && outer_y && !(inside_x && inside_y);

    // Draw selected bounding box color or pass original pixel
    assign pixel_out = box_detected ? box_color : pixel_in;

endmodule
