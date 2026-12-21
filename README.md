# PU-ANN
## QueenField

![QueenField](../main/icon.jpg)

**Attention Neural Network for a Processing Unit on Chip verified with UVM/OSVVM/FV**

## HDL regression

Run these targets from the project root with Python 3.9 or later, GHDL and Icarus Verilog.

```sh
make -C sim/vhdl/verification/procedures/intelligence/modeling/ann/top/ghdl audit
make -C sim/vhdl/verification/procedures/intelligence/modeling/ann/top/ghdl parity
```

The audit checks named ports and compiles each implementation in a separate work library. Select one floating-point implementation, one controller family and one trainer per build. The standard and convolutional controllers share design unit names, as do the FNN and PNN trainers. The ANN bus build uses the controller under `intelligence/modeling/ann/top`.

Parity tests use independent expected values. Integer results and zero are exact. For the finite binary64 test vectors the limit is 32 ULP, with a relative limit of 2e-13 for nonzero magnitudes below 1e-14. RTL samples must also match bit for bit across languages. These checks cover selected inputs and do not guarantee IEEE 754 behavior for exceptional or subnormal operands.

For PU bus coverage, run `make simulate` in the corresponding OSVVM simulator directory. Vivado 2022.2 runs the DUT in XSim and GHDL replays the checked transactions from `system.trace` through OSVVM. Use `GHDL_OSVVM` to select a compatible GHDL executable, preferably the LLVM backend. Set `OSVVM` to the OSVVM source directory if the sibling MPSoC-NoC checkout is elsewhere.

## Interface migration from 8322d62

Use named connections and match the current VHDL declarations. Dimension counters use `CONTROL_SIZE` bits and samples use `DATA_SIZE` bits. Check the range before narrowing a legacy dimension. The compatibility unit `accelerator_vector_transpose` retains a full-width length and returns successive partial dot products. The final sample coincides with `READY`.

For bus access, instantiate the desired wrapper under `architecture/{pu,soc,mpsoc}/interface`. The PU register map is defined in `architecture/pu/common/accelerator_top`. The SoC and MPSoC use register transactions in place of the old control-only ports. Bank offsets are 0x000 and 0x100. The SIMD SoC broadcasts command, dimension and push writes. The MIMD MPSoC controls each bank independently. A completion takes priority over an acknowledgement on the same clock edge.

The PNN trainer needs the hidden state stream and its time and position enables. Vector and matrix trainer differentiation accept X in time-major order, with L varying fastest. They emit zero for the first time step and then the sample difference multiplied by `LENGTH_IN`. Use the FNN trainer for parameter gradients.
