# Parameterized ALU

A parameterized combinational arithmetic logic unit implemented in
Verilog-2005, featuring shared arithmetic hardware, 11 operations,
four status flags, and automated functional verification.

## Overview

- Configurable operand width, defaulting to 32 bits
- Signed and unsigned arithmetic and comparisons
- Logical and arithmetic shift operations
- Shared addition and subtraction datapath
- Self-checking directed, exhaustive, randomized, and boundary testbenches
- Automated multi-width regression testing
- Generic gate-level synthesis using Yosys

## Architecture

![ALU architecture](docs/alu_architecture.svg)

Addition and subtraction share a common arithmetic datapath through
conditional operand inversion and carry-in selection.

## Operation Encoding

| Opcode | Operation | Description |
|--------|-----------|-------------|
| `0000` | ADD | A + B |
| `0001` | SUB | A - B |
| `0010` | AND | Bitwise AND |
| `0011` | OR | Bitwise OR |
| `0100` | XOR | Bitwise XOR |
| `0101` | NOT | Bitwise inversion of A |
| `0110` | SLL | Logical left shift |
| `0111` | SRL | Logical right shift |
| `1000` | SRA | Arithmetic right shift |
| `1001` | SLT | Signed less-than comparison |
| `1010` | SLTU | Unsigned less-than comparison |
| `1011–1111` | Reserved | Zero result |

Operand B specifies the shift amount for shift operations.
Arithmetic results are truncated to the configured operand width.

## Status Flags

| Flag | Description |
|------|-------------|
| Zero | Result equals zero |
| Negative | Most significant result bit is set |
| Carry | Addition carry-out or subtraction no-borrow indicator |
| Overflow | Signed arithmetic result exceeds the representable range |

Carry and overflow are cleared for non-arithmetic operations.

## Verification Results

| Test suite | Width | Tests | Errors |
|------------|-------|------:|-------:|
| Directed | 4 | 21 | 0 |
| Exhaustive | 4 | 4,096 | 0 |
| Randomized and boundary | 4 | 16,044 | 0 |
| Randomized and boundary | 8 | 16,044 | 0 |
| Randomized and boundary | 16 | 16,044 | 0 |
| Randomized and boundary | 32 | 16,044 | 0 |
| **Total** | | **68,293** | **0** |

The exhaustive testbench covers every binary input combination of the
4-bit ALU, including all reserved opcodes.

The randomized testbench uses reproducible stimulus, independent behavioral
reference calculations, and explicit arithmetic and shift boundary cases.

## Waveform Analysis

![Directed verification waveforms](docs/alu_waveforms.png)

### Shared Arithmetic Datapath

![Shared arithmetic waveforms](docs/shared_arithmetic.png)

## Synthesis and Optimization

The 32-bit ALU was synthesized using Yosys before and after introducing
a shared arithmetic datapath.

| Metric | Original | Optimized |
|--------|---------:|----------:|
| High-level addition cells | 3 | 2 |
| Generic logic cells | 1,614 | 1,584 |
| Multiplexer cells | 176 | 165 |
| Sequential cells | 0 | 0 |

The optimization reduced the generic logic cell count by 30 cells
(1.86%), while preserving all verified functionality.

These results describe generic synthesis rather than technology-specific
physical area, power consumption, or timing performance.

## Running the Project

### Requirements

- Icarus Verilog
- Yosys
- GTKWave (optional)
- Graphviz (optional)

### Run All Verification Suites

From the repository root in Windows CMD:

```cmd
scripts\run_tests.bat
```

The regression script compiles and executes all six simulations and returns
a nonzero exit code if any verification suite fails.

### Run Synthesis

From a terminal configured with Yosys:

```cmd
if not exist build mkdir build
yosys -l build/alu_synth.log -s scripts/synth.ys
```

### Regenerate the Architecture Diagram

```cmd
dot -Tsvg build/alu_architecture.dot -o docs/alu_architecture.svg
```

### Inspect Waveforms

```cmd
gtkwave build/alu.vcd docs/alu.gtkw
```

Generated simulation and synthesis artifacts are stored locally in
`build/` and excluded from version control.

## Technologies

Verilog-2005, Icarus Verilog, GTKWave, Yosys, Graphviz, Git and GitHub.