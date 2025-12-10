# Button Device Driver

This `button.c` file compiles to a .ko format. Once loaded, it allows Linux r/w access via the plaintext file `/sys/devices/platform/ff200040.button/state`.

The `state` register is a 2-bit counter that is incremented when the button is pressed.

## Building

The Makefile in this directory cross-compiles the driver. Update the `KDIR` variable to point to your linux-socfpga repository directory.

Run `make` in this directory to build to kernel module.

## Device tree node

Use the following device tree node:
```dts
button: adc@ff200040 {
    compatible = "mcabee,button";
    reg = <0xff200040 4>;
};
```

## Register map

As indicated by the device tree node, the memory space should start at 0xff200040

| Offset | Name  | Purpose                                                  |
|--------|-------|----------------------------------------------------------|
| 0x40   | state | 2-bit counter that increments when the button is pressed |