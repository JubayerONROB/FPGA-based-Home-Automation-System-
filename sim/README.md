# Controller simulation

Run from the repository root with Icarus Verilog 11 or later.

```sh
iverilog -g2012 -s home_tb -o home.vvp fan_light_pass.v sim/home_tb.sv
vvp home.vvp +waves
```

The test drives active-low IR sequences for one entry and one exit.
It reads the occupancy digit through the multiplexed display pins, checks
fan operation with both temperature levels, tries incorrect and correct
passwords, and verifies that reset closes the gate and clears the light.
A failed check stops the simulation with a nonzero exit status.

Open `home.vcd` in GTKWave to inspect the signals. Omit `+waves` to skip
waveform generation. The 10 ns clock period is for simulation only.

Icarus reports two warnings in the existing controller. The 5,000,000
timer reload exceeds 20 bits, and the constant decimal-point assignment
has an empty sensitivity list. This test checks that access persists for
one cycle after the password changes. It does not verify the full timeout
or the decimal point.
