# Pulse Width Modifer RGB Device Driver

This `pwm_rgb.c` file compiles to a .ko format. Once loaded, it allows linux r/w access via the plaintext files corresponding to the registers located in `/sys/devices/platform/ff200020.pwm_rgb`.

The duty cycle registers are in the binary format 13.12 (W.F) and indicate the uptime of the of the 5V pulse sent to a channel of the RGB LED.

The pwm period register is in the binary format 25.19 (W.F) and is the PWM period in milliseconds.

## Building

The Makefile in this directory cross-compiles the driver. Update the `KDIR` variable to point to your linux-socfpga repository directory.

Run `make` in this directory to build to kernel module.

## Device tree node

Use the following device tree node:
```dts
pwm_rgb: pwm_rgb@ff200020 {
    compatible = "mcabee,pwm_rgb";
    reg = <0xff200020 16>;
};
```

## Register map

These should start at 0xff200020

| Offset | Name         | Purpose                    |
|--------|--------------|----------------------------|
| 0x20   | r_duty_cycle | Duty cycle register for r  |
| 0x24   | g_duty_cycle | Duty cycle register for g  |
| 0x28   | b_duty_cycle | Duty cycle register for b  |
| 0x2C   | pwm_period   | Period of the pwm          |