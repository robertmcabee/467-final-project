# LED Device Driver

This `led.c` file compiles to a .ko format. Once loaded, it allows Linux r/w access via the plaintext file `/sys/devices/platform/ff200030.led/pattern_selection`.

The `pattern_selection` register selects a pattern (from 0 though 3) for the led to flash.

## Building

The Makefile in this directory cross-compiles the driver. Update the `KDIR` variable to point to your linux-socfpga repository directory.

Run `make` in this directory to build to kernel module.

## Device tree node

Use the following device tree node:
```dts
led: adc@ff200030 {
    compatible = "mcabee,led";
    reg = <0xff200030 4>;
};
```

## Register map

As indicated by the device tree node, the memory space should start at 0xff200030

| Offset | Name              | Purpose                         |
|--------|-------------------|---------------------------------|
| 0x30   | pattern_selection | the pattern that the led blinks |