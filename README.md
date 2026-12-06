# LIF Spiking Neuron — RTL Design

![SystemVerilog](https://img.shields.io/badge/RTL-SystemVerilog-087E8B) ![Fixed Point](https://img.shields.io/badge/Fixed%20Point-Q4.8-087E8B) ![Verification](https://img.shields.io/badge/Reference%20Vectors-20%2F20%20Passed-brightgreen) ![Simulation](https://img.shields.io/badge/Simulator-Icarus%20Verilog-blue)

A register-transfer-level implementation of a **Leaky Integrate-and-Fire (LIF) spiking neuron**, developed for Computer Architecture — Computer Assignment 1 (CA1).

The design processes eight binary synaptic inputs using signed 12-bit fixed-point arithmetic, a shared ALU, a synchronous weight ROM, and a 19-state finite-state machine. The membrane potential is retained between input samples, and an output spike is generated whenever the updated potential reaches the threshold.

## Overview

| Feature | Implementation |
| --- | --- |
| Neuron model | Discrete-time Leaky Integrate-and-Fire |
| Synaptic inputs | 8 binary spikes |
| Numeric representation | Signed 12-bit Q4.8, two's complement |
| Leakage coefficient | 1/4, implemented with arithmetic shifts |
| Synaptic weights | 8 × 12-bit synchronous ROM |
| Control architecture | 19-state FSM, sequential synaptic accumulation |
| Top-level module | `LFI_Neuron` |
| Recorded processing latency | 40 clock cycles per sample |
| Reference verification | 20/20 samples passed; zero membrane error |

## Neuron Model

For an input spike vector $s_i[k]$, the synaptic current is

$$I_{\mathrm{in}}[k]=\sum_{i=0}^{7}w_i s_i[k], \qquad s_i[k]\in\{0,1\}.$$

The discrete membrane update is

$$\widetilde V[k+1]=V[k]+\frac{V_{\mathrm{rest}}-V[k]}{4}+I_{\mathrm{in}}[k].$$

In RTL, the two divisions are performed separately using arithmetic right shifts. With $v$, $r$ and $j$ denoting raw fixed-point integers, the actual arithmetic is

$$\widetilde v=v-(v\mathbin{\gg}2)+(r\mathbin{\gg}2)+j,$$

where both shifts are signed arithmetic shifts (`>>> 2` in SystemVerilog). This distinction matters because rounding each term separately can differ from shifting the difference.

The spike and reset rules are

$$s_{\mathrm{out}}[k+1]=\begin{cases}1 & \widetilde V[k+1]\ge V_{\mathrm{th}}\\0 & \text{otherwise}\end{cases}$$

$$V[k+1]=\begin{cases}V_{\mathrm{rest}} & s_{\mathrm{out}}[k+1]=1\\\widetilde V[k+1] & \text{otherwise}.\end{cases}$$

### Fixed-point representation

A signed 12-bit raw integer $x$ represents $x/256$. The resolution is $2^{-8}$ and the representable range is $[-8,\,7.99609375]$.

The supplied reference test uses the following parameters (the threshold and resting potential are configurable inputs):

| Parameter | Raw integer | Q4.8 value |
| --- | ---: | ---: |
| Resting potential | -26 | -0.1015625 |
| Threshold | 256 | 1.0 |
| Initial membrane potential | -26 | -0.1015625 |

The ROM contents, indexed from input bit 0 to bit 7, are `[6, 31, 7, 12, 17, 44, 34, 28]` in raw Q4.8 units. See [`Weights.mif`](docs/Weights.mif).

## Hardware Architecture

```mermaid
flowchart LR
    S[8-bit input spikes] --> SR[Spike input register]
    C[3-bit synapse counter] --> ROM[Weight ROM]
    C --> SEL[Weight selection]
    SR --> SEL
    ROM --> SEL
    SEL --> MUX[ALU input multiplexers]
    REG[Membrane / rest / threshold / current / temporary registers] --> MUX
    MUX --> ALU[12-bit signed ALU]
    ALU --> REG
    REG --> OUT[Spike output register]
    REG --> V[Membrane and current outputs]
    FSM[19-state controller] -. control .-> REG
    FSM -. control .-> C
    FSM -. control .-> MUX
    FSM -. opcode .-> ALU
    C -. last synapse .-> FSM
    OUT -. spike status .-> FSM
```

The controller and datapath are integrated in [`LFI_Neuron.sv`](src/top/LFI_Neuron.sv). An editable hardware schematic is available in [`LIF_Datapath_Editable.drawio`](docs/diagrams/LIF_Datapath_Editable.drawio).

### Datapath

- **Registers:** 12-bit membrane, resting potential, threshold, accumulated current and temporary values; 8-bit input spike register; 1-bit output spike register.
- **Synaptic integration:** a 3-bit counter selects each ROM weight; the corresponding input spike selects either that weight or zero. The selected values are accumulated sequentially.
- **Shared arithmetic:** operand multiplexers route the register values and selected weight to a single ALU.
- **Feedback:** the updated membrane is stored internally and reset to the resting potential after firing.

| ALU opcode | Operation | RTL result |
| --- | --- | --- |
| `00` | Addition | `A + B` |
| `01` | Subtraction | `A - B` |
| `10` | Arithmetic right shift | `A >>> 2` |
| `11` | Signed threshold comparison | `(A >= B) ? 1 : 0` |

### Controller

The FSM uses state-based control with conditional register loading. Its sequence includes a wait state for the synchronous ROM and a final conditional membrane reset.

```mermaid
flowchart TD
    S0[ S0: Idle / valid ] -->|start = 1| S1[S1: Load inputs and enabled parameters]
    S1 -->|start = 0| S2[S2: First-step membrane initialization]
    S2 --> LEAK[S3–S8: Membrane leakage and rest contribution]
    LEAK --> S9[S9: Clear current and counter]
    S9 --> S18[S18: Wait for ROM]
    S18 --> S10[S10: Add selected weight]
    S10 --> S11[S11: Store current]
    S11 -->|More synapses| S18
    S11 -->|Last synapse| SUM[S12–S13: Add current to membrane]
    SUM --> CMP[S14: Threshold comparison]
    CMP --> S15[S15: Wait]
    S15 --> S16[S16: Register spike]
    S16 --> S17[S17: Reset membrane if fired]
    S17 --> S0
```

## Top-level Interface

| Port | Direction | Width | Description |
| --- | --- | ---: | --- |
| `clk` | Input | 1 | System clock |
| `rst` | Input | 1 | Active-high reset |
| `start` | Input | 1 | Start processing; deassert to leave input loading |
| `Vth_en` | Input | 1 | Enable threshold register loading |
| `Vrest_en` | Input | 1 | Enable resting-potential register loading |
| `V_n` | Input | 12 | Declared voltage input; not selected by the current datapath |
| `V_rest` | Input | 12 | Resting potential, Q4.8 |
| `Vth` | Input | 12 | Firing threshold, Q4.8 |
| `input_spike` | Input | 8 | Binary synaptic input vector |
| `valid` | Output | 1 | Controller idle / ready; returns high after processing |
| `spike_out` | Output | 1 | Registered firing decision |
| `Vn_out` | Output | 12 | Stored membrane potential after conditional reset |
| `Iin_out` | Output | 12 | Accumulated synaptic current |

After reset, the first transaction initializes the membrane from the resting-potential register rather than `V_n`. Subsequent transactions retain the previous membrane state. Drive a one-clock `start` pulse while `valid` is high, keep the input data stable through the loading state, and wait for `valid` to return high before starting the next sample.

## Verification Results

The recorded integrated simulation compares the RTL against 20 instructor-provided reference vectors, including the accumulated current and firing decision.

| Metric | Recorded result |
| --- | ---: |
| Reference samples passed | 20 / 20 |
| Membrane mismatches | 0 |
| Maximum absolute membrane error | 0 LSB |
| Spike mismatches | 0 |
| Synaptic current mismatches | 0 |
| Firing samples (one-based) | 8, 13, 17 |
| Cycles per sample | 40 |

### Membrane Potential and Output Spikes

![Membrane potential and output spikes](docs/plots/membrane_and_spikes.png)

### Verification Error

![Per-sample verification error](docs/plots/verification_error.png)

The original test vectors are available in [`Test.csv`](docs/Test.csv), and the measured results in [`neuron_comparison.csv`](docs/results/neuron_comparison.csv). These results describe the supplied reference run, not exhaustive verification or FPGA timing measurements.

## Repository Structure

```text
.
├── src/
│   ├── controller/
│   │   └── controller.sv
│   ├── datapath/
│   │   ├── alu.sv
│   │   ├── counter3b.sv
│   │   ├── datapath.sv
│   │   ├── dff.sv
│   │   ├── mux2to1.sv
│   │   ├── mux2to1b12.sv
│   │   ├── mux4to1.sv
│   │   ├── mux8to1b1.sv
│   │   ├── reg12b.sv
│   │   ├── reg8b.sv
│   │   └── rom.sv
│   └── top/
│       └── LFI_Neuron.sv
├── tb/datapath_tb/            # Component and datapath testbenches
├── docs/
│   ├── diagrams/              # Editable hardware schematic
│   ├── plots/                 # Recorded verification figures
│   ├── results/               # RTL/reference comparison CSV
│   ├── Test.csv
│   └── Weights.mif
├── scripts/plot_neuron.R       # Base R plotting script
├── Makefile                   # Compilation and simulation targets
├── run-tests.sh               # Batch SystemVerilog tests
└── CA#01.pdf                  # Original assignment specification
```

## Running the Project

### Prerequisites

- Icarus Verilog (`iverilog` and `vvp`) with SystemVerilog support
- GNU Make and Bash
- R (`Rscript`), for regenerating plots
- Python and Cocotb 2.x, for the optional integrated reference test

On Debian/Ubuntu:

```bash
sudo apt install iverilog make r-base python3-venv
```

Run commands from the repository root. Before simulation, replace the machine-specific absolute path in [`rom.sv`](src/datapath/rom.sv) with a path relative to the project root:

```systemverilog
$readmemb("docs/Weights.mif", rom);
```

### SystemVerilog simulation

```bash
make run TEST=alu_tb
make run TEST=datapath_tb
make run TEST=datapath_functional_tb
```

Run the nine testbenches selected by the batch script:

```bash
make test
```

The script writes logs to `docs/test_logs/`. The functional datapath test is not included in that batch list and can be invoked separately as shown above.

### Integrated Cocotb verification (optional)

The recorded reference run was produced using Cocotb. The Python test and `run_top.py` runner are supplied in the archived verification bundle, rather than in the current repository tree. To reproduce it, restore `tests/test_neuron.py` and `tests/run_top.py` from that bundle, then run:

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install 'cocotb>=2,<3'
python tests/run_top.py
```

The current Makefile points to `tests/run.py`; update `COCOTB_RUNNER` to `tests/run_top.py` if using `make test-python` or `make test-all`. The legacy `compile.tcl`, `run_sim.tcl`, and `plot_results.R` files in the supplied archive are empty and are not required for this workflow.

### Regenerate the plots

```bash
Rscript scripts/plot_neuron.R
```

The script reads the comparison CSV and writes the two PNG figures to `docs/plots/`. No external R packages are required.

## Scope and Limitations

- The design is a single-neuron RTL implementation, not a complete spiking neural network.
- The ALU uses fixed-width two's-complement arithmetic without saturation; overflow behavior outside the supplied reference range has not been exhaustively verified.
- The 40-cycle figure is recorded simulation latency, not an FPGA clock-frequency or throughput benchmark.
- FPGA synthesis, resource utilization, timing closure and physical implementation results are not included.

## Assignment

Computer Architecture — CA1: **LIF Spiking Neuron RTL Design**.

See the [original assignment specification](CA%2301.pdf) for the required model and design context.
