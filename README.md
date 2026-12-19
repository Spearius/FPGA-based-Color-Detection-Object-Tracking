# FPGA-Based Real-Time Color Detection and Object Tracking

In this design, the system receives video data from a laptop and processes it through the Digilent Zybo Z7-10 FPGA development board. The HDMI signal is converted into pixel data, processed through the development board, and transmitted to an external monitor at a resolution of 1280 × 720 pixels and a refresh rate of 60 Hz.

As a video plays on the external monitor, the system detects red, green, and blue objects and tracks their movement by placing bounding boxes around the detected color regions. The onboard switches allow the user to enable or disable individual colors and control the visibility of the bounding boxes. The onboard RGB LED lights up according to the colors being tracked.  

## Hardware and Software Used

### Hardware
- **Digilent Zybo Z7-10 FPGA Development Board**
- **External HDMI Monitor** - Displays processed video and bounding boxes
- **HDMI Cables** - Video input and output connections

### Software and Development Tools
- **Vivado 2023.1**
  - Verilog Hardware Description Language (HDL)

### Onboard Switch Assignments

| Switch | OFF (0) | ON (1) |
| --- | --- | --- |
| SW0 | Disables red detection | Enables red detection |
| SW1 | Disables green detection | Enables green detection |
| SW2 | Disables blue detection | Enables blue detection |
| SW3 | Displays bounding boxes | Hides bounding boxes |

**Note:** SW3 does not disable color detection or object tracking. It only controls whether the bounding boxes are displayed on the external monitor.

## System Architecture

Below is the block diagram of the full hardware implementation.

![Full System Block Diagram](Images/Full_System_Block_Diagram.png)  

The block diagram uses pre-designed Intellectual Property (IP) cores, including the HDMI receiver and transmitter cores provided by Digilent. Other blocks available in the Vivado IP Catalog were configured, including the Clocking Wizard, Constants, Utility Vector Logic, Integrated Logic Analyzer (ILA), and Zynq Processing System. However, the Zynq Processing System was not utilized for video processing in this version of the project.

Additional custom-written Verilog modules were implemented, including the Color Detector, Pixel Coordinates, Object Tracker, Bounding Box, and Tracking Control modules. There are 22 block instances in this version of the project.

Below is a description of the main IP cores and custom-written modules used in the design.

### Clocking Wizard Block

**Block instance:** `clk_wiz_0`

The Zybo Z7-10 provides a 125 MHz system clock. This clock is input into the Clocking Wizard, where it is converted into a 200 MHz reference clock for the HDMI receiver. Incoming video signals may not arrive perfectly aligned with the receiver's sampling clock. The 200 MHz reference clock helps calibrate the receiver's adjustable input delay circuits so that the incoming data can be reliably decoded.

Another clock frequency utilized is 74.25 MHz. This is the recovered pixel clock, which comes from the incoming HDMI signal from the laptop rather than the Clocking Wizard. This clock is also discussed in the Pixel Coordinates Block section.

### HDMI Interface Blocks

<table>
  <tr>
    <th align="center">dvi2rgb_0 (HDMI Receiver)</th>
    <th align="center">rgb2dvi_0 (HDMI Transmitter)</th>
  </tr>
  <tr>
    <td width="50%">
      <img src="Images/dvi2rgb_0_Configuration.png" width="100%">
    </td>
    <td width="50%">
      <img src="Images/rgb2dvi_0_Configuration.png" width="100%">
    </td>
  </tr>
</table>

**Block instances:** `dvi2rgb_0`, `rgb2dvi_0`

The HDMI receiver receives digital video data through the HDMI RX port on the Zybo using a signaling method known as Transition-Minimized Differential Signaling (TMDS). This incoming signal is decoded so that the custom Verilog modules can process the video data.

Each pixel contains 24 bits of color information, coming from three individual 8-bit color components: red, green, and blue. The Digilent IP uses RBG ordering:

| Component | Bit range |
| --- | --- |
| Red | `[23:16]` |
| Blue | `[15:8]` |
| Green | `[7:0]` |

The receiver also provides horizontal and vertical synchronization information for each video row and frame, video data enable (VDE), and the recovered 74.25 MHz pixel clock.

The HDMI transmitter performs the reverse operation of the receiver by encoding the processed pixel data back into an HDMI-compatible signal and sending it to the external monitor through the HDMI TX port. It uses the same recovered pixel clock.

### Color Detection Block

**Block instance:** `color_detector_0`  

This block determines whether each incoming pixel belongs to red, green, or blue. The 24-bit pixel data from the HDMI receiver is separated into three individual 8-bit color components. The block detects the color by comparing the intensity of each component against predefined thresholds.

For example, if the red component is at least 150 and both the green and blue components are no greater than 80, the pixel is detected as red.

| Detected color | Red | Green | Blue |
| --- | ---: | ---: | ---: |
| Red | ≥ 150 | ≤ 80 | ≤ 80 |
| Green | ≤ 80 | ≥ 150 | ≤ 80 |
| Blue | ≤ 80 | ≤ 80 | ≥ 150 |

The color detector uses the video data enable and color selection signals to determine which pixels should be detected. A single color detection block provides three independent detection signals to the corresponding object trackers.

### Pixel Coordinates Block

**Block instance:** `pixel_coordinates_0`  

Aside from determining which color threshold is met, the system must also know where the detected pixel is located within the video frame. This block uses two counters to determine the X and Y coordinates as pixels are scanned row by row.

A horizontal resolution of 1280 pixels requires coordinate values from 0 to 1279. An 11-bit counter is needed because 2¹⁰ = 1024 is not sufficient, while 2¹¹ = 2048 is sufficient.

A vertical resolution of 720 pixels requires coordinate values from 0 to 719. A 10-bit counter is needed because 2⁹ = 512 is not sufficient, while 2¹⁰ = 1024 is sufficient.

| Coordinate | Active range | Counter width |
| --- | --- | ---: |
| X | 0–1279 | 11 bits |
| Y | 0–719 | 10 bits |

This module uses the recovered 74.25 MHz pixel clock to determine the rate at which incoming pixel locations are processed.

### Object Tracking Blocks  

**Block instances:** `object_tracker_0`, `object_tracker_1`, `object_tracker_2`

This block determines the boundaries of the detected color region. The coordinates received from the pixel coordinate block are examined whenever a matching pixel is detected throughout the video frame.

The module maintains four coordinate boundaries:

- `x_min`: leftmost detected pixel
- `x_max`: rightmost detected pixel
- `y_min`: topmost detected pixel
- `y_max`: bottommost detected pixel

These boundaries are continuously updated throughout the frame. At the frame transition, the results are made available for drawing the bounding box. The object validity signal indicates whether a matching color region was detected.

Three separate object tracker instances allow separate coordinate boundaries to be maintained simultaneously for red, green, and blue.

### Bounding Box Blocks

**Block instances:** `bounding_box_0`, `bounding_box_1`, `bounding_box_2`  

This block draws the bounding box around the detected color region. The current pixel coordinates are compared against the four boundaries determined by the object tracker. If the current pixel is located within the three-pixel-wide bounding box border, the original pixel color is replaced with the specified bounding box color. Otherwise, the original pixel data passes through unchanged.

Three bounding box modules are connected in series so that all three color overlays can be displayed on the same video output. Each module receives a constant defining its bounding box color.

| Color | 24-bit hexadecimal value (RBG order) |
| --- | --- |
| Red | `FF0000` |
| Green | `0000FF` |
| Blue | `00FF00` |

### Tracking Control Block

**Block instance:** `tracking_control_0`  

This module allows the user to physically interact with the system using the four onboard switches and visually by looking at the onboard RGB LED. The switch signals and LED outputs are assigned to physical board pins through the constraint file.

| Switch | OFF (0) | ON (1) |
| --- | --- | --- |
| SW0 | Disables red detection | Enables red detection |
| SW1 | Disables green detection | Enables green detection |
| SW2 | Disables blue detection | Enables blue detection |
| SW3 | Displays bounding boxes | Hides bounding boxes |

The onboard RGB LED lights up depending on the colors of the objects being tracked. When multiple colors are detected, their LED channels illuminate together. For example, detecting red and green objects produces a combined yellow LED color.

| LED color | Valid red signal | Valid green signal | Valid blue signal |
| --- | ---: | ---: | ---: |
| Red | 1 | 0 | 0 |
| Green | 0 | 1 | 0 |
| Blue | 0 | 0 | 1 |
| Yellow | 1 | 1 | 0 |
| Magenta | 1 | 0 | 1 |
| Cyan | 0 | 1 | 1 |
| White | 1 | 1 | 1 |
| OFF | 0 | 0 | 0 |

### Integrated Logic Analyzer (ILA) Block  

<p align="center">
  <img src="Images/ila_0_Configuration.png" width="32%">
  <img src="Images/ila_0_Configuration2.png" width="32%">
  <img src="Images/ila_0_Configuration3.png" width="32%">
</p>

**Block instance:** `ila_0`  

This block was used for hardware debugging to monitor and verify internal signals while the FPGA operated in real time. The test shown in the ILA capture was performed to verify red color detection, pixel coordinates, and object boundaries.

The analyzer was configured to trigger on the rising edge (R) of the `red_detected` signal. The incoming pixel data transitions from `000000` (black) to `FF0000` (red), then returns to black. When the input transitions to red, the `red_detected` signal asserts to 1 and the color detector's test output transitions to `FFFFFF` (white). When the input returns to black, the detection signal de-asserts to 0.

The X coordinate begins changing when VDE transitions to 1, while the Y coordinate remains constant at `0C8` (200 decimal). The capture shows that active pixels are being scanned within the same video row. At the displayed zoom level, the X coordinate changes too frequently to read individual counter values; a closer view can verify its increments.

Together, the captured signals verify that red pixels are being detected during active video and that the pixel position and object tracking information are being processed. Below is the simulation waveform:  

![ILA Simulation Waveform](Images/IntegratedLogicAnalyzerSimulation.png)  

## Design Results

Below is the final system output:

[▶ Watch Color Object Tracking Demonstration](Videos/ColorObjectTrackingVideo.mp4)

These outputs are from two different computer monitors using the same video at different timestamps. In both outputs, the system applies bounding boxes around the colors that it was designed to track. In the first image, red, green, and blue round objects have bounding boxes around them. In the second image, the same operation is performed on hemisphere-shaped objects.

The system is only designed to track red, green, and blue, so the yellow hemisphere correctly does not have a bounding box around it. During this demonstration, all three detection switches are enabled and SW3 is off to display the bounding boxes.

This confirms that the system functions as intended.

## Utilization Report

![Implementation Utilization Report](Images/Utilization_Report.png)

| Resource | Used | Available | Utilization |
| --- | ---: | ---: | ---: |
| LUTs | 2,684 | 17,600 | 15.25% |
| Slice registers | 3,744 | 35,200 | 10.64% |
| Block RAM tiles | 3.5 | 60 | 5.83% |

The Integrated Logic Analyzer (ILA) and its supporting debug circuitry consumed the majority of the logic resources because they were used to capture and monitor internal signals during hardware testing. Each object tracker utilized 31 LUTs and 90 registers. The bounding box modules used approximately 86 LUTs and zero registers due to their use of combinational logic.

## Conclusion  

The design was successfully implemented using the Digilent Zybo Z7-10 FPGA development board while using the Zynq processor system. Using Vivado and Vitis with
Verilog HDL, the system was able to receive HDMI video at 720p picture quality and 60Hz refresh rate. It was capable of detecting red, green, and blue colored objects simultaneously, one object of each color at a time. Throughout the development process, there were some challenges encountered which involved distorted images and clock synchronization issues. However, it was resolved after running live simulations using Vivado's Integrated Logic Analyzer (ILA) tool to observe the internal signals.  

Although the design successfully achieved the objective, there are some noticeable limitations. For example, the objects were detected primarily on their RGB values versus shape or texture. Portions of the background can also produce false detections causing the bounding box to inaccurately size around the intended object and different lighting and shadows can push the object outside the RGB thresholds which would cause detection inaccuracies. Another limitation is if there are multiple objects of the same color, the system will attempt to enclose all in a single bounding box versus boxing them individually. Future improvements would be necessary to increase the reliability in terms of accuracy.  

Overall, this system design provided valuable hands-on experience in hardware and software implementation and in-depth knowledge of how video can be processed through FPGA hardware. It demonstrates how individual digital hardware modules can integrate together to create a functional color detection and object tracking system while utilizing a relatively small percentage of available FPGA resources.
