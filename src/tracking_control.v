`timescale 1ns / 1ps

module tracking_control
    (
        input wire pixel_clk,
        input wire vsync_in,
        input wire video_locked,
        input wire [3:0] sw,
        input wire red_valid,
        input wire green_valid,
        input wire blue_valid,

        output reg [2:0] color_sel = 3'b000,
        output wire box_enable,
        output wire led6_r,
        output wire led6_g,
        output wire led6_b
    );

    (* ASYNC_REG = "TRUE" *) reg [3:0] sw_meta = 4'b0000;
    (* ASYNC_REG = "TRUE" *) reg [3:0] sw_sync = 4'b0000;

    reg vsync_prev = 1'b0;
    reg [11:0] pwm_count = 12'd0;

    wire pwm_on;

    // Synchronize physical switches
    always @(posedge pixel_clk)
        begin
            sw_meta <= sw;
            sw_sync <= sw_meta;
        end

    // Update selected colors at the frame boundary
    always @(posedge pixel_clk)
        begin
            vsync_prev <= vsync_in;
    
            if (vsync_in && !vsync_prev)
                begin
                    color_sel <= sw_sync[2:0];
                end
        end

    // RGB LED brightness control
    always @(posedge pixel_clk)
        begin
            pwm_count <= pwm_count + 1'b1;
        end

    // 25 percent PWM duty cycle
    assign pwm_on = (pwm_count[11:10] == 2'b00);

    // Bounding box enable
    assign box_enable = sw_sync[3];

    // RGB LED color control
    assign led6_r = video_locked && pwm_on && red_valid;
    assign led6_g = video_locked && pwm_on && green_valid;
    assign led6_b = video_locked && pwm_on && blue_valid;

endmodule
