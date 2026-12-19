`timescale 1ns / 1ps

module object_tracker
    (
        input wire pixel_clk,           // Processes each incoming pixes
        input wire rst,                 // Resets tracking module
        input wire vsync_in,            // Identifies frame boundary
        input wire color_detected,      // Color pixel frame
        input wire [10:0] x_coord,      // Current horizontal position
        input wire [9:0] y_coord,       // Current vertical position

        output reg [10:0] x_min,        // Left Boundary
        output reg [10:0] x_max,        // Right Boundary
        output reg [9:0] y_min,         // Top Boundary
        output reg [9:0] y_max,         // Bottom Boundary
        output reg object_valid         // Objected Found
    );

    reg [10:0] x_min_temp;
    reg [10:0] x_max_temp;
    reg [9:0] y_min_temp;
    reg [9:0] y_max_temp;
    reg object_found;
    reg frame_started;
    reg vsync_prev;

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
    
    // Object boundary tracking
    always @(posedge pixel_clk)
        begin
            if (reset_sync[1])
                begin
                    x_min <= 0;
                    x_max <= 0;
                    y_min <= 0;
                    y_max <= 0;
        
                    x_min_temp <= 0;
                    x_max_temp <= 0;
                    y_min_temp <= 0;
                    y_max_temp <= 0;
        
                    object_found <= 0;
                    object_valid  <= 0;
                    frame_started <= 0;
                    vsync_prev  <= 0;
                end
            else
                begin
                    vsync_prev <= vsync_in;
        
                    // Detect beginning of vertical synchronization
                    if (vsync_in && !vsync_prev)
                        begin
                            // Save completed frame boundaries
                            if (frame_started && object_found)
                                begin
                                    x_min <= x_min_temp;
                                    x_max <= x_max_temp;
                                    y_min <= y_min_temp;
                                    y_max <= y_max_temp;
                
                                    object_valid <= 1;
                                end
                            else
                                object_valid <= 0;
            
                            // Prepare for the next frame
                            object_found <= 0;
                            frame_started <= 1;
                        end
                    else if (frame_started && !vsync_in && color_detected)
                        begin
                            // First detected red pixel
                            if (!object_found)
                                begin
                                    x_min_temp <= x_coord;
                                    x_max_temp <= x_coord;
                                    y_min_temp <= y_coord;
                                    y_max_temp <= y_coord;
                
                                    object_found <= 1;
                                end
                            else
                                begin
                                    // Update horizontal boundaries
                                    if (x_coord < x_min_temp)
                                        x_min_temp <= x_coord;
                
                                    if (x_coord > x_max_temp)
                                        x_max_temp <= x_coord;
                
                                    // Update vertical boundaries
                                    if (y_coord < y_min_temp)
                                        y_min_temp <= y_coord;
                
                                    if (y_coord > y_max_temp)
                                        y_max_temp <= y_coord;
                                end
                        end
                end
        end

endmodule
