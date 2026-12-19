`timescale 1ns / 1ps

module pixel_coordinates
    (
        input wire pixel_clk,
        input wire rst,
        input wire vde_in,
        input wire vsync_in,

        output reg [10:0] x_coord,
        output reg [9:0]  y_coord
    );

    reg vde_prev;

    // Synchronize reset release
    (* ASYNC_REG = "TRUE" *)
    reg [1:0] reset_sync;

    always @(posedge pixel_clk or posedge rst)
        begin
            if (rst)
                reset_sync <= 2'b11;
            else
                reset_sync <= {reset_sync[0], 1'b0};
        end

    // Pixel coordinate counters
    always @(posedge pixel_clk)
        begin
            if (reset_sync[1] || vsync_in)
                begin
                    x_coord  <= 0;
                    y_coord  <= 0;
                    vde_prev <= 0;
                end
            else
                begin
                    vde_prev <= vde_in;
        
                    // Horizontal coordinate
                    if (vde_in)
                        x_coord <= x_coord + 1'b1;
                    else
                        x_coord <= 0;
        
                    // Vertical coordinate
                    if (vde_prev && !vde_in)
                        y_coord <= y_coord + 1'b1;
                end
        end

endmodule
