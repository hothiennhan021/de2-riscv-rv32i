# RISC-V (RV32I) Single-Cycle & Multi-Cycle Processors on Altera DE2

A gate-level schematic implementation of **Single-Cycle (`riscv_sc`)** and **Multi-Cycle (`riscv_mc`)** 32-bit **RISC-V (RV32I)** processors supporting **16 core instructions**, built 100% in **Quartus II Schematic (`.bdf`)** for the **Altera (Terasic) DE2** FPGA board (`Cyclone II EP2C35F672C6`).

> **Course Project** — `CE118.R13: Digital Logic Design`  
> Faculty of Computer Engineering, University of Information Technology (UIT) — VNU-HCM  
> **Instructor:** M.Sc. Hồ Ngọc Diễm  
> **Author:** Hồ Thiện Nhân (`23521073`)

---

## Key Features

- **100% Schematic (`.bdf`) Design**: Both `RISCV_SingleCycle` and `RISCV_MultiCycle` use **29/29 active `.bdf` modules** built from basic logic gates and flip-flops (no Verilog/VHDL source files, 0 Megafunction IP / 0 M4K memory bits).
- **16 RV32I Instructions**: Full support for arithmetic, logic, signed comparison, memory load/store, conditional branches, jump-and-link, and upper immediate (`add, sub, and, or, xor, slt, addi, andi, ori, slti, lw, sw, beq, bne, jal, lui`), with `x0` hardwired to `0`.
- **Optimized 32-Bit Datapath**:
  - **Hybrid 32-bit Adder (`add32.bdf`)**: 8-bit Carry Look-Ahead (`add8`) + three 8-bit Carry-Select (`csel8`) blocks with inter-byte carry look-ahead (`K3 = COA2 + COB2·COA1 + COB2·COB1·K1`).
  - **12-State Multi-Cycle FSM (`mc_control.bdf`)**: Direct ASM-to-gate control (`S0..S11`), pre-computing branch targets in `S1: DECODE` (`beq`/`bne` in 3 cycles, `lw` in 5 cycles, all others in 4 cycles) and safely returning unsupported opcodes to `S0: FETCH`.
  - **Direct `ALUOut` Memory Addressing**: Multi-cycle `AdrSrc` MUX routes `ALUOut` directly to memory to shorten the critical path (`Fmax` up to `74.63 MHz`).
- **DE2 Board Integration & MMIO**: Drives `HEX7..0` (8× 7-segment), `LEDR[17:0]`, `SW[17:0]`, and `KEY[3:0]`; includes glitch-free clock selector (`clkgen.bdf`: `3.125 MHz` auto clock or `KEY[0]` single-step), 2-FF synchronized reset release (`KEY[1]`), and 32-bit `CYCLES` / `INSTRET` hardware performance counters on the Multi-Cycle processor.
- **Verified Across 3 Benchmark Programs**: `prog_test` (all 16 instructions + MMIO), `prog_fib` (`F(21) = 10946`), and `prog_sort` (8-element Bubble Sort in RAM) — matching RARS reference registers and passing 6/6 post-synthesis ModelSim-Altera (`.vo`) simulations.

---

## Supported Instruction Set (16 RV32I Instructions)

| Group | Instructions | Opcode | `funct3` / `funct7[5]` | Format | SC Cycles | MC Cycles |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: |
| **R-type (ALU)** | `add`, `sub`, `and`, `or`, `xor`, `slt` | `0x33` | `000(0/1)`, `111`, `110`, `100`, `010` | R | 1 | 4 |
| **I-type (ALU)** | `addi`, `andi`, `ori`, `slti` | `0x13` | `000`, `111`, `110`, `010` | I | 1 | 4 |
| **Load** | `lw` | `0x03` | `010` | I | 1 | 5 |
| **Store** | `sw` | `0x23` | `010` | S | 1 | 4 |
| **Branch** | `beq`, `bne` | `0x63` | `000` (`beq`), `001` (`bne`) | B | 1 | 3 |
| **Jump** | `jal` | `0x6F` | `-` | J | 1 | 4 |
| **Upper Imm** | `lui` | `0x37` | `-` | U | 1 | 4 |

---

## Architecture & Schematics

### Single-Cycle Processor (`riscv_sc.bdf`)
Harvard architecture with separate instruction ROM (`imem_c`) and data/MMIO subsystem (`memio`), completing every instruction in 1 clock cycle (`CPI = 1.00`).

![Single-Cycle RISC-V Schematic](docs/images/riscv_sc_schematic.png)

### Multi-Cycle Processor (`riscv_mc.bdf`)
Unified Von Neumann memory (`memsys_mc`), 6 architectural/intermediate registers (`IR`, `OldPC`, `Data`, `A`, `B`, `ALUOut`), shared `alu32`, and hardware `CYCLES` / `INSTRET` counters.

![Multi-Cycle RISC-V Schematic](docs/images/riscv_mc_schematic.png)

### 12-State Control FSM (`mc_control.bdf`)
![12-State FSM ASM Chart](docs/images/fsm_12state_asm.png)

---

## Memory Map & MMIO

| Address Range | Region | Size / Width | Description |
| :--- | :--- | :---: | :--- |
| `0x0000 - 0x00FF` | Instruction ROM (`imem_c`) | 64 × 32-bit | Combinational instruction memory |
| `0x2000 - 0x203F` | Data RAM (`dmem16`) | 16 × 32-bit | Synchronous register-based RAM |
| `0x7F00` | `HEXV` (R/W) | 32-bit | 8× 7-segment display (`HEX7..HEX0`) |
| `0x7F04` | `LEDRV` (R/W) | 18-bit | 18 red LEDs (`LEDR[17:0]`) |
| `0x7F08` | `SW` (Read) | 18-bit | 18 slide switches (`SW[17:0]`) |
| `0x7F0C` | `KEY` (Read) | 4-bit | 4 push buttons (`KEY[3:0]`) |
| `0x7F10` | `CYCLES` (Read, MC) | 32-bit | Total clock cycle counter |
| `0x7F14` | `INSTRET` (Read, MC) | 32-bit | Retired instruction counter (`LOAD = IRWrite`) |

---

## Simulation & Verification

All 3 benchmark programs (`prog_test`, `prog_fib`, `prog_sort`) were verified against RARS reference values, functional `.vwf` waveforms in Quartus II, and post-synthesis `.vo` gate-level simulations in ModelSim-Altera (6/6 configurations, including mid-execution reset tests).

### Single-Cycle (`riscv_sc`) — Core Instructions (`prog_test`, cycles 33–45)
Verifies `lui`, `sw`, `lw`, `sub` (`ZERO = 1`), taken `beq` (`002c -> 0034`, skipping `0030`), signed `slt`/`slti`, and bitwise `and`/`or`.
![Single-Cycle Core Waveform](docs/images/wave_sc_core.png)

### Single-Cycle (`riscv_sc`) — MMIO & Halt (`prog_test`, cycles 53–62)
Reads `SW = 2A5A5`, latches `LEDRV = 2A5A5`, latches `HEXV = 00000037` (`55`), and halts at `PC = 00000090` (cycle 61).
![Single-Cycle MMIO Waveform](docs/images/wave_sc_end.png)

### Multi-Cycle (`riscv_mc`) — FSM States, `HEXV` Latch & Halt (`prog_test`, cycles 223–238)
Shows 5-cycle `lw` (`001 -> 002 -> 004 -> 008 -> 010`), 4-cycle `sw` (`001 -> 002 -> 004 -> 020`) latching `HEXV = 00000037` at cycle `232`, and entering `end` at `CYCLES = 237`, `INSTRET = 61` (`CPI = 3.89`).
![Multi-Cycle Waveform](docs/images/wave_mc_end.png)

---

## Synthesis & Performance Comparison

Measured in **Quartus II 13.0 SP1** targeting **Cyclone II `EP2C35F672C6`** (`TimeQuest Slow Model 85°C`):

| Program | Architecture | Cycles | CPI | LEs | FFs | Fmax (MHz) | Exec Time (us) | Expected `HEX7..0` |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| `prog_test` | Single-Cycle (`riscv_sc`) | 61 | 1.00 | 2,207 (7%) | 1,009 (3%) | 54.30 | 1.12 | `00000037` (55) |
| `prog_test` | Multi-Cycle (`riscv_mc`) | 237 | 3.89 | 3,167 (10%) | 1,854 (6%) | **74.63** | 3.18 | `00000037` (55) |
| `prog_fib` | Single-Cycle (`riscv_sc`) | 108 | 1.00 | 1,552 (5%) | 785 (2%) | 68.95 | 1.57 | `00002AC2` (10946) |
| `prog_fib` | Multi-Cycle (`riscv_mc`) | 412 | 3.81 | 3,055 (9%) | 1,854 (6%) | **73.72** | 5.59 | `00002AC2` (10946) |
| `prog_sort` | Single-Cycle (`riscv_sc`) | 558 | 1.00 | 1,920 (6%) | 913 (3%) | 57.28 | 9.74 | `013579CF` |
| `prog_sort` | Multi-Cycle (`riscv_mc`) | 2,225 | 3.99 | 3,147 (9%) | 1,854 (6%) | **74.19** | 29.99 | `013579CF` |

| Resource & Fmax Comparison | CPI & Execution Time Comparison |
| :---: | :---: |
| ![LE FF Fmax Chart](docs/images/benchmark_le_ff_fmax.png) | ![CPI and Time Chart](docs/images/benchmark_cpi_time.png) |

---

## Running on Altera DE2

Six pre-compiled bitstreams (50 MHz timing-clean, 0 errors) are provided in `NapKit/`:

| Bitstream (`NapKit/`) | Top-Level | DE2 LE / FF | `CPUCLK` Setup Slack | Expected `HEX7..0` |
| :--- | :--- | :---: | :---: | :---: |
| `sc_prog_test.sof` | `riscv_de2` | 2,141 / 1,021 | `+285.17 ns` | `00000037` |
| `sc_prog_fib.sof` | `riscv_de2` | 826 / 285 | `+298.04 ns` | `00002AC2` |
| `sc_prog_sort.sof` | `riscv_de2` | 1,837 / 925 | `+287.42 ns` | `013579CF` |
| `mc_prog_test.sof` | `riscv_mc_de2` | 3,160 / 1,865 | `+296.28 ns` | `00000037` |
| `mc_prog_fib.sof` | `riscv_mc_de2` | 3,086 / 1,865 | `+293.63 ns` | `00002AC2` |
| `mc_prog_sort.sof` | `riscv_mc_de2` | 3,149 / 1,865 | `+297.19 ns` | `013579CF` |

**DE2 Controls:**
- `SW[17]`: `1` = automatic clock (`3.125 MHz`), `0` = manual single-step via `KEY[0]`.
- `KEY[1]`: synchronized system reset (active-low).
- `SW[16:0]`: switch input for `prog_test` (mirrored to `LEDR` after reset).
- `SW[14:13]` *(Multi-Cycle only)*: display mux for `HEX7..0` (`00`: `HEXV`, `01`: `PC`, `10`: `CYCLES`, `11`: `INSTRET`).
- `LEDG[8:0]` *(Multi-Cycle only)*: live FSM state indicators (`LEDG[0..7] = S0..S7`, `LEDG[8] = S8..S11`).

---

## Repository Structure

```text
de2-riscv-rv32i/
├── RISCV_SingleCycle/          # Quartus II project (29 .bdf modules, .qpf/.qsf/.sdc, .vwf)
├── RISCV_MultiCycle/           # Quartus II project (29 .bdf modules, .qpf/.qsf/.sdc, .vwf)
├── ChuongTrinh/                # Assembly sources (.asm) & pre-generated imem_c.bdf ROMs
│   ├── prog_test/
│   ├── prog_fib/
│   └── prog_sort/
├── NapKit/                     # 6 pre-compiled .sof bitstreams for Altera DE2
├── docs/
│   ├── BaoCao_CE118_23521073.pdf
│   ├── Slide_CE118_23521073.pptx
│   └── images/                 # Schematics, waveforms, and benchmark charts
└── DOC_TRUOC.txt               # Quick Vietnamese setup notes
```

## Documentation

- **Full Project Report (PDF):** [`docs/BaoCao_CE118_23521073.pdf`](docs/BaoCao_CE118_23521073.pdf)
- **Defense Presentation (PPTX):** [`docs/Slide_CE118_23521073.pptx`](docs/Slide_CE118_23521073.pptx)
