<div align="center">

# 1 Kbit 8T SRAM with AXI4-Lite-Style Interface

**A 32x32 8T SRAM designed in 45 nm CMOS, with Verilog control logic that connects the memory to a processor-style bus.**

[![CI](https://github.com/aayushsudagani/sram-8t-1kbit-axi4lite/actions/workflows/ci.yml/badge.svg)](https://github.com/aayushsudagani/sram-8t-1kbit-axi4lite/actions/workflows/ci.yml)
![Verilog](https://img.shields.io/badge/RTL-Verilog-1f6feb)
![Cadence](https://img.shields.io/badge/Circuit-Cadence%20Virtuoso-c8102e)
![Genus](https://img.shields.io/badge/Synthesis-Cadence%20Genus-c8102e)
![Simulator](https://img.shields.io/badge/Sim-Icarus%20Verilog-2ea44f)
![Process](https://img.shields.io/badge/Process-45%20nm-8250df)

</div>

## Table of Contents

- [Overview & Motivation](#overview--motivation)
- [Demo](#demo)
- [Architecture / How It Works](#architecture--how-it-works)
- [Key Features](#key-features)
- [Results](#results)
- [Getting Started](#getting-started)
- [Repository Structure](#repository-structure)
- [Limitations & Roadmap](#limitations--roadmap)
- [Team](#team)

## Overview & Motivation

Reading a standard 6T SRAM cell disturbs the value it stores, and the problem grows as the supply voltage drops. An 8T cell adds two transistors that form a separate read path, so a read no longer touches the storage nodes.

This project compares 6T and 8T cells, builds a 1 Kbit (32 words x 32 bits) 8T array with its peripheral circuits, and adds Verilog logic to access a memory of that size over a bus.

## Demo

<!-- Replace docs/demo-placeholder.svg with a waveform screenshot or GIF -->
<p align="center">
  <img src="docs/demo-placeholder.svg" alt="Demo placeholder: AXI4-Lite write and read waveform" width="750">
</p>

## Architecture / How It Works

```mermaid
flowchart TD
    A["Bus master"] --> B["AXI slave"]
    B --> C["Registers"]
    C --> D["Controller"]
    D --> E["SRAM model"]
    classDef rtl fill:#1f6feb,stroke:#1f6feb,color:#ffffff
    class B,C,D,E rtl
```

Software reaches the memory through four registers:

| Address | Register | Use |
| :---: | :--- | :--- |
| 0 | Control | Write 2 to store a word, or 1 to fetch one |
| 1 | Address | Word address, 0 to 31 |
| 2 | Write data | 32-bit value to store |
| 3 | Read data | Last word fetched |

To write a word, set the address and write data, then write 2 to Control. To read one, set the address, write 1 to Control, wait at least two clocks, then read register 3.

The transistor-level array and the Verilog were simulated separately. In the Verilog, `sram_model.v` is a behavioral stand-in for the array.

### 8T bitcell

<p align="center">
  <img src="docs/images/8t-bitcell.jpg" alt="Schematic of the 8T bitcell, with a separate two-transistor read path on the right" width="750">
</p>

### 32x32 array

<p align="center">
  <img src="docs/images/array-32x32.png" alt="Schematic of the 32x32 SRAM array" width="520">
</p>

## Key Features

- **Separates reads from storage:** two extra transistors keep read operations away from the stored value.
- **Doubles read stability:** read noise margin rises from 156 mV (6T) to 331 mV (8T), even at a lower supply voltage.
- **Covers the full memory path:** precharge, sense amplifier, wordline driver, row decoder and array are all designed at transistor level.
- **Tests every word:** a self-checking testbench covers all 32 addresses, then 2,000 random accesses with stalled handshakes.

## Results

### 6T and 8T cells

Simulated in Cadence Virtuoso. Each cell was sized as a standard, low-power or high-speed version.

| Cell | Supply | Hold SNM | Read SNM | Write margin | Static power per cell |
| :--- | ---: | ---: | ---: | ---: | ---: |
| 6T standard | 1.00 V | 331.6 mV | 156 mV | 168 mV | 27.6 nW |
| 6T low-power | 0.80 V | 252.8 mV | 30.5 mV | 50 mV | 157 nW |
| 6T high-speed | 1.00 V | 327.3 mV | 107.4 mV | 110.5 mV | 1.84 µW |
| **8T standard** | **0.85 V** | **384.6 mV** | **330.6 mV** | **84.6 mV** | **305 nW** |
| 8T low-power | 0.80 V | 325.9 mV | 321.0 mV | 42.7 mV | 157 nW |
| 8T high-speed | 0.90 V | 368.8 mV | 343.3 mV | not measured | 661 nW |

SNM is static noise margin: the higher it is, the more noise the cell tolerates. The supply voltages differ, so the rows are not a like-for-like comparison. The 8T cell pays for its read stability with a lower write margin and, in the standard version, higher static power.

### Array simulation

<p align="center">
  <img src="docs/images/array-transient.png" alt="Transient simulation of the 32x32 array showing wordlines and bitlines" width="750">
</p>

### Control logic synthesis

Cadence Genus, 100 MHz clock, slow corner. These figures cover the bus interface, registers and controller only, **not the SRAM array**.

| Metric | Value |
| :--- | ---: |
| Standard cells | 517 |
| Setup slack | 7.59 ns |
| Estimated power | 571 µW |

## Getting Started

### Prerequisites

[Icarus Verilog](https://github.com/steveicarus/iverilog). On Ubuntu:

```bash
sudo apt-get update
sudo apt-get install -y git iverilog
```

### Installation

```bash
git clone https://github.com/aayushsudagani/sram-8t-1kbit-axi4lite.git
cd sram-8t-1kbit-axi4lite
```

### Run the simulation

```bash
bash run_sim.sh
```

The run should end with:

```text
1001 reads checked, 0 mismatches
PASS
```

## Repository Structure

```text
.
├── rtl/
│   ├── mem_axi_top.v       Top level
│   ├── axi4_lite_slave.v   Bus interface
│   ├── mem_top.v           Connects the registers and memory
│   ├── addr_mapping.v      Address routing
│   ├── reg_block.v         Control, address and data registers
│   ├── sram_wrapper.v      Controller plus memory model
│   ├── sram_controller.v   Access state machine
│   └── sram_model.v        Behavioral 32x32 memory
├── tb/                     Basic and self-checking testbenches
├── docs/images/            Circuit schematics and simulation plots
└── run_sim.sh              Runs both testbenches
```

## Limitations & Roadmap

- **Simplified bus:** the interface uses AXI4-Lite handshakes but leaves out `WSTRB`, `BRESP` and `RRESP`, numbers registers 0 to 3 instead of using byte addresses, and expects write address and data together. It will not connect directly to standard AXI IP.
- **No busy flag:** software must leave two clocks between starting an access and the next command.
- **Schematic level only:** there is no layout or post-layout simulation, and the circuit files are not included.

Planned next:

- [ ] Complete the AXI4-Lite signals and byte addressing
- [ ] Add a status register with a busy flag
- [ ] Compare the cells at the same supply voltage

## Team

Four-person course project (EC3152) at IIIT Manipur, 2026, including **Sudagani Sai Ayush**. [GitHub](https://github.com/aayushsudagani) | [LinkedIn](https://www.linkedin.com/in/aayush-sudagani-a1251b368)

<!-- Add your teammates' names here, with their permission. -->
