# Ultrasonic Radar: Real-Time Data Acquisition with Arduino

A low-cost radar that sweeps a 150° arc with an ultrasonic sensor on a servo motor, streams angle and distance readings over serial, and draws them live as a radar screen on the PC.

![Radar screen](images/radar_screen_2.png)

## How it works

```mermaid
flowchart LR
  S[HC-SR04<br/>ultrasonic sensor] -->|echo time| A[Arduino Uno]
  M[SG90 servo<br/>15° to 165°] --- S
  A -->|controls| M
  A -->|"serial 9600 baud<br/>'angle,distance.'"| P[Processing app<br/>radar display]
```

1. The **Arduino** moves the servo one degree at a time between 15° and 165° and back.
2. At each step it fires the HC-SR04 and measures the echo time, then converts it to centimetres: `distance = duration × 0.034 / 2` (speed of sound, there and back).
3. It sends each reading over serial as `angle,distance.`
4. The **Processing** app reads the stream asynchronously (`bufferUntil('.')`), parses each pair and redraws the radar:
   - range arcs at 10, 20, 30 and 40 cm and angle lines every 30°
   - a green beam at the current servo angle
   - a red mark at the detected object's position when it is within 40 cm
   - a fading trail (`fadeSpeed`) and a status bar with angle, distance and *In Range* / *Out of Range*
   - press **S** to save a timestamped screenshot

## Hardware

| Part | Connection |
|---|---|
| Arduino Uno | USB to the PC |
| HC-SR04 ultrasonic sensor | Trig → D2, Echo → D3, 5 V, GND |
| SG90 servo | Signal → D9, 5 V, GND |
| Breadboard and jumper wires | Common 5 V and GND |

| | |
|---|---|
| ![Hardware setup](images/hardware_setup.jpg) | ![Setup with laptop](images/hardware_with_laptop.jpg) |

## Run it

1. Open `arduino/arduino_radar/arduino_radar.ino` in the Arduino IDE and upload it to the board.
2. Open `processing/radar_display/radar_display.pde` in [Processing](https://processing.org).
3. Run it once: the console prints the list of serial ports. Change the index in `Serial.list()[4]` to your Arduino's port and run again.

## Screens

| Sweep | Detection |
|---|---|
| ![Sweep](images/radar_screen_1.png) | ![Detection](images/radar_screen_3.png) |

## Results

The system tracks objects reliably within the 40 cm display range, with low latency between the physical detection and the mark on screen.

## Next steps

- Extend the displayed range to 200 cm or more
- Log every reading to CSV for later analysis
- Stream the data to the cloud (e.g. Google Sheets or Firebase) for remote monitoring
- Replace the HC-SR04 with a LIDAR sensor for better precision

## Skills shown

Data acquisition · sensors and actuators · serial communication · real-time visualisation · Arduino (C++) · Processing (Java)

*Coursework for Data Acquisition and Collection Systems, Data Analysis degree, Instituto Politécnico da Guarda, 2025/26.*
