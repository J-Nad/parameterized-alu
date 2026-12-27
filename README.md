# Parameterized ALU

A configurable, combinational arithmetic logic unit (ALU) implemented in
Verilog-2005, supporting 11 operations and four status flags.

Designed with an emphasis on reusable RTL, parameterization, independent
reference modeling, and automated functional verification.

## Features

- Configurable operand width (default: 32 bits)
- 11 arithmetic, logical, shift, and comparison operations
- Four status flags: zero, negative, carry, and signed overflow
- Defined behavior for reserved opcodes
- Self-checking, task-based testbenches
- Exhaustive, randomized, and boundary verification
- Reproducible pseudorandom stimulus

## Supported Operations

| Opcode | Operation | Description |
|--------|-----------|-------------|
| `0000` | ADD | Addition |
| `0001` | SUB | Subtraction |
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

Shift operations use operand B as the shift amount.

## Status Flags

| Flag | Description |
|------|-------------|
| Zero | Result is zero |
| Negative | Most significant bit of the result is set |
| Carry | Unsigned carry-out for addition; no-borrow indicator for subtraction |
| Overflow | Signed arithmetic result exceeds the representable range |

Carry and overflow are cleared for non-arithmetic operations.

## Verification

The verification environment includes manually calculated directed tests,
exhaustive input enumeration, and randomized stimulus evaluated against a
behavioral reference model.

| Verification method | Operand width | Tests | Errors |
|---------------------|---------------|------:|-------:|
| Directed | 4-bit | 21 | 0 |
| Exhaustive | 4-bit | 4,096 | 0 |
| Randomized and boundary | 4-bit | 16,044 | 0 |
| Randomized and boundary | 8-bit | 16,044 | 0 |
| Randomized and boundary | 16-bit | 16,044 | 0 |
| Randomized and boundary | 32-bit | 16,044 | 0 |
| **Total** | | **68,293** | **0** |

The randomized testbench executes 1,000 tests per opcode and 44 additional
arithmetic and shift boundary tests for each operand width.

## Waveform Analysis

![ALU simulation waveforms](docs/alu_waveforms.png)

Waveforms are generated using Icarus Verilog and inspected using GTKWave.

## Repository Structure

```text
parameterized-alu/
├── rtl/
│   └── alu.v
├── tb/
│   ├── alu_tb.v
│   ├── alu_exhaustive_tb.v
│   └── alu_random_tb.v
├── docs/
│   ├── alu.gtkw
│   └── alu_waveforms.png
├── .gitignore
└── README.md
```

Generated simulation files are stored locally in `build/` and excluded
from version control.

## Running the Testbenches

### Requirements

- Icarus Verilog
- GTKWave (optional, for waveform analysis)

Create a `build/` directory in the repository root before running the
following commands.

### Directed Verification

```cmd
iverilog -g2005 -Wall -s alu_tb -o build/alu.vvp rtl/alu.v tb/alu_tb.v
vvp build/alu.vvp
```

### Exhaustive Verification

```cmd
iverilog -g2005 -Wall -s alu_exhaustive_tb -o build/alu_exhaustive.vvp rtl/alu.v tb/alu_exhaustive_tb.v
vvp build/alu_exhaustive.vvp
```

### Randomized and Boundary Verification

```cmd
iverilog -g2005 -Wall -s alu_random_tb -Palu_random_tb.WIDTH=32 -o build/alu_random.vvp rtl/alu.v tb/alu_random_tb.v
vvp build/alu_random.vvp
```

Change the `WIDTH` parameter override to test a different configuration.
Currently verified widths are 4, 8, 16, and 32 bits.

### View Waveforms

```cmd
gtkwave build/alu.vcd docs/alu.gtkw
```

## Development Progress

- [x] Parameterized RTL implementation
- [x] Directed self-checking verification
- [x] Task-based verification
- [x] Exhaustive verification
- [x] Randomized and boundary verification
- [x] Multi-width verification
- [ ] C++ reference model
- [ ] Automated regression testing
- [ ] Synthesis and hardware analysis