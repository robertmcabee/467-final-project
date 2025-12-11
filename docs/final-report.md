# Final Report

This is a hardware-software design project for the DE10 Nano. The registers for four hardware components are placed on the Avalon Bus interface for software side r/w access.

## System Overview
    Our system contains a total of 14 active registers, 8 of which we access through software. 8 registers (3 accessed) are dedicated to the ADC monitor, 4 registers (3 accessed) are dedicated to the pwm controller, 1 register is dedicated to the custom push button counter, and 1 register is dedicated to the led pattern state. 
    <br />
    Additionally, our system has 2 input devices and 2 output devices. Our input devices include our 3 potentiometers (device 1) and our custom push button (device 2). Our output devices include our RGB LED (device 1) and our custom led (device 2). The exact connections can be seen in our circuit diagram.
    <br />
    Finally, our system requires device driver implementations to be funtional. Using the avalon bus and HPS, we access our registers from the linux kernel. The details for implementing these drivers can be found in readme files within the linux and sw project folders. For full operation, we provide bash files to cycle between operations and manage our registers through software.
    <br />
    Our ADC input device constantly reads in a voltage on a 5 volt scale and updates the lower 12 bits of its registers accordingly. LAlthough 8 registers are allocated for the purpose of reading from the 8 on-board ADC devices, we only access the lower 3. 
    <br />
    Our RGB output device maintains 4 registers. The first 3 correspond to red, green, and blue colors. The final register corresponds to the base period for the RGB system. The red, green, and blue color outputs are controlled by the lower 12 bits of their corresponding registers by implemeting proportional duty cycles to those 12-bit values.

### Diagrams / Architecture
System Architecture Diagram:
![System Architecture Diagram](assets/Final_System_Architecture.png)
Circuit Diagram:
![Circuit Diagram](assets/Final_circuit_diagram.png)

### Memory Map

Registers start at `ff200000`

| Offset | Name              | Purpose                                                  |
|--------|-------------------|----------------------------------------------------------|
| 0x0    | CH_0              | Channel 0 value                                          |
| 0x0    | udpate            | Manually update values                                   |
| 0x4    | CH_1              | Channel 1 value                                          |
| 0x4    | auto_update       | enable/disable auto update                               |
| 0x8    | CH_2              | Channel 2 value                                          |
| 0xC    | CH_3              | Channel 3 value                                          |
| 0x10   | CH_4              | Channel 4 value                                          |
| 0x14   | CH_5              | Channel 5 value                                          |
| 0x18   | CH_6              | Channel 6 value                                          |
| 0x1C   | CH_7              | Channel 7 value                                          |
| 0x20   | r_duty_cycle      | Duty cycle register for r signal                         |
| 0x24   | g_duty_cycle      | Duty cycle register for g signal                         |
| 0x28   | b_duty_cycle      | Duty cycle register for b signal                         |
| 0x2C   | pwm_period        | Period of the PWM                                        |
| 0x30   | pattern_selection | selects the pattern that the led component blinks        |
| 0x40   | state             | 2-bit counter that increments when the button is pressed |

## Custom Component 1: Button

The button component uses one of the DE10 Nano's onboard push buttons. When pressed, it increments a 2-bit counter. The button uses an async conditioner made up of a synchronizer, debouncer, and one pulse modules to take an async signal and return a high for exactly one clock cycle. 

`linux/button/button.c` file compiles to a .ko format. Once loaded, it allows Linux r/w access via the plaintext file `/sys/devices/platform/ff200040.button/state`.

## Custom Component 2: LED

The LED component drives a 5V pulse via the DE10 Nano's GPIO. The `pattern_selection` register selects a pattern (from 0 though 3) for the led to flash.

`linux/led/led.c` file compiles to a .ko format. Once loaded, it allows Linux r/w access via the plaintext file `/sys/devices/platform/ff200030.led/pattern_selection`.

## Conclusion

While the majority of this project was a review of previous projects, it was a helpful exercise. I relied heavily on my earlier notes and came away more confident in my abilities.

I struggled to understand exactly what the ADC IP Core does and how to implement it in the top level file, so a little more documentation on that would have been helpful.

The main pain point was Quartus and Platform Desginer. The long compile times slowed down iteration and testing, and some WSL filesystem issues were the primary roadblock we faced.

## Suggestions

I think the the class should be geared around development on Linux. Even though some students won't be able to set up dual-boot, I enjoyed my  experience with it and would recommend it. I think it makes sense to do Linux-specific programming on a Linux system, and it avoids the issues of WSL.

