# 467-final-project

This is a hardware-software design project for the DE10 Nano. The registers for four hardware components are placed on the Avalon Bus interface for software side r/w access. See [final-report.md](/docs/final-report.md) and the READMEs in the subfolders for more information.

## Structure

- `docs` contains documentation. 
- `hdl` contains the VHDL component code.
- `linux` contains the device tree and Linux drivers.
- `quartus` contains the files belonging to and for Quartus.
- `sw` contains scripts that allow hw components to interface with each other.
- `utils` contains various utilities that are helpful during development.

