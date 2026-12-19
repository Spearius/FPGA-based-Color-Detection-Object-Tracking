`timescale 1ns / 1ps

module hdmi_720p_test
    (
        input  logic pixel_clk,
        input  logic rst,

        output logic [23:0] rgb_out,
        output logic hsync_out,
        output logic vsync_out,
        output logic vde_out
    );

    // 720p resolution and timing
    localparam int H_ACTIVE = 1280;
    localparam int H_FRONT  = 110;
    localparam int H_SYNC   = 40;
    localparam int H_BACK   = 220;
    localparam int H_TOTAL  = 1650;

    localparam int V_ACTIVE = 720;
    localparam int V_FRONT  = 5;
    localparam int V_SYNC   = 5;
    localparam int V_BACK   = 20;
    localparam int V_TOTAL  = 750;

    // Pixel position counters
    logic [10:0] h_count;
    logic [9:0]  v_count;

    // Horizontal and vertical counters
    always_ff @(posedge pixel_clk or posedge rst) begin
        if (rst) begin
            h_count <= 0;
            v_count <= 0;
        end
        else begin
            if (h_count == H_TOTAL - 1) begin
                h_count <= 0;

                if (v_count == V_TOTAL - 1)
                    v_count <= 0;
                else
                    v_count <= v_count + 1'b1;
            end
            else begin
                h_count <= h_count + 1'b1;
            end
        end
    end

    // Generate the video signals
    always_comb begin

        // Green using Digilent R-B-G byte ordering
        rgb_out = 24'h0000FF;

        // Active video region
        vde_out = (h_count < H_ACTIVE) &&
                  (v_count < V_ACTIVE);

        // Horizontal synchronization (active high)
        hsync_out = (h_count >= H_ACTIVE + H_FRONT) &&
                    (h_count < H_ACTIVE + H_FRONT + H_SYNC);

        // Vertical synchronization (active high)
        vsync_out = (v_count >= V_ACTIVE + V_FRONT) &&
                    (v_count < V_ACTIVE + V_FRONT + V_SYNC);

    end

endmodule
