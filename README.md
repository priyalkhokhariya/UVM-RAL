# 🔧 UVM RAL Bit-Bash Verification — APB Register Model

A **UVM Register Abstraction Layer (RAL)** based verification environment for an APB slave register module. This project uses the built-in `uvm_reg_bit_bash_seq` to automatically verify the read/write accessibility of every register field in the DUT.

---

## 📋 Table of Contents

- [Overview](#overview)
- [Architecture](#architecture)
- [Directory Structure](#directory-structure)
- [Register Map](#register-map)
- [Prerequisites](#prerequisites)
- [How to Run (Aldec Riviera-PRO)](#how-to-run-aldec-riviera-pro)
---

## 📖 Overview

This project verifies an **APB slave register block** using the UVM RAL methodology. The DUT (`apb_register_m`) contains four 32-bit memory-mapped registers accessible via the APB protocol. The testbench uses:

- **UVM RAL model** (`model_reg`) — mirror of the DUT registers
- **APB UVC** — driver, monitor, sequencer, and adapter
- **Bit-Bash Test** — built-in UVM sequence that writes and reads every accessible bit to verify register field access policies (RW, RO, etc.)

---

## 🏗️ Architecture

```
┌────────────────────────────────────────────────────────────┐
│                        Testbench (top)                     │
│                                                            │
│   ┌──────────────────────────────────────────────────┐     │
│   │                 bit_bash_test                     │     │
│   │                                                  │     │
│   │   ┌──────────────────────────────────────────┐   │     │
│   │   │              apb_env                     │   │     │
│   │   │                                          │   │     │
│   │   │   ┌────────────┐    ┌──────────────┐     │   │     │
│   │   │   │  apb_agent │    │  RAL Model   │     │   │     │
│   │   │   │            │    │  (model_reg) │     │   │     │
│   │   │   │ ┌────────┐ │    └──────┬───────┘     │   │     │
│   │   │   │ │  sqr   │ │           │             │   │     │
│   │   │   │ │  drv   │◄├───adapter─┘             │   │     │
│   │   │   │ │  mon   │ │                         │   │     │
│   │   │   │ └────────┘ │    ┌──────────────┐     │   │     │
│   │   │   └──────┬─────┘    │  predictor   │     │   │     │
│   │   │          └──────────┤              │     │   │     │
│   │   │                     └──────────────┘     │   │     │
│   │   └──────────────────────────────────────────┘   │     │
│   └──────────────────────────────────────────────────┘     │
│                          │                                  │
│                     APB Interface                           │
│                          │                                  │
│              ┌───────────▼───────────┐                      │
│              │   DUT (apb_register_m)│                      │
│              │                       │                      │
│              │  CTRL_REG   [0x00] RW │                      │
│              │  DATA_REG   [0x04] RW │                      │
│              │  DATA_OUT   [0x08] RO │                      │
│              │  STATUS_REG [0x0C] RO │                      │
│              └───────────────────────┘                      │
└────────────────────────────────────────────────────────────┘
```

---

## 📁 Directory Structure

```
RAL/
├── README.md                 # This file
├── tb.sv                     # Top-level testbench module
├── library.cfg               # Aldec Riviera-PRO library configuration
│
├── APB/                      # APB UVC (Universal Verification Component)
│   ├── apb_pkg.sv            # Package — includes all APB + RAL files
│   ├── apb_intf.sv           # APB interface definition
│   ├── apb_seq_item.sv       # Transaction (sequence item)
│   ├── apb_sequence.sv       # Basic randomized sequence
│   ├── apb_sequencer.sv      # Sequencer
│   ├── apb_driver.sv         # APB protocol driver
│   ├── apb_monitor.sv        # APB bus monitor
│   ├── apb_agent.sv          # Agent (bundles sqr + drv + mon)
│   ├── apb_adapter.sv        # RAL ↔ APB adapter (reg2bus / bus2reg)
│   ├── apb_env.sv            # Environment (agent + RAL + predictor)
│   └── apb_test.sv           # Bit-bash test class
│
├── DUT/                      # Design Under Test
│   └── design.sv             # APB slave register module
│
└── ral/                      # Register Abstraction Layer
    └── reg_pkg.sv            # RAL model (register & register block classes)
```

---

## 📝 Register Map

| Address | Register     | Access | Description                                    |
|---------|-------------|--------|------------------------------------------------|
| `0x00`  | `CTRL_REG`  | RW     | Control register — bit[0] is `start` pulse     |
| `0x04`  | `DATA_REG`  | RW     | Input data register                            |
| `0x08`  | `DATA_OUT`  | RO     | Output data (latched after operation completes)|
| `0x0C`  | `STATUS_REG`| RO     | Status — `{error, busy, done}`                 |
| `0x10`  | `STATUS_CLR`| W1C    | Status Clear — bit[0] clears done, bit[1] error|

---

## ✅ Prerequisites

Before running this project, ensure the following are installed and configured:

### 1. Aldec Riviera-PRO

- **Version:** 2020.04 or later (with UVM 1.2 / IEEE 1800.2 support)
- **License:** A valid Riviera-PRO license must be active
- Verify installation:
  ```bash
  which vsimsa
  vsim -version
  ```

### 2. UVM Library

- Riviera-PRO ships with a **built-in UVM library** — no separate download needed
- The UVM package (`uvm_pkg`) and macros (`uvm_macros.svh`) are available out of the box

### 3. Operating System

- **Linux** (Ubuntu 20.04+ / CentOS 7+ recommended)
- Bash shell



---

## 🚀 How to Run (Aldec Riviera-PRO)

### Step 1 — Navigate to the Project Directory

```bash
cd /home/priyal/RAL
```

### Step 2 — Create the Work Library

```bash
vlib work
```

> This creates the `work` library where compiled design units are stored.

### Step 3 — Compile the Design and Testbench

```bash
vlog -dbg -uvmver 1800.2-2020 +incdir+APB +incdir+DUT +incdir+ral tb.sv
```

**Flag explanation:**

| Flag                          | Purpose                                                   |
|-------------------------------|-----------------------------------------------------------|
| `-dbg`                        | Enable debug capabilities and waveform access             |
| `-uvmver 1800.2-2020`         | Select specific IEEE UVM version built into the simulator |
| `+incdir+...`                 | Add directories to the include search path                |
| `tb.sv`                       | Top-level file. (Contains nested `include` directives)    |

### Step 4 — Run the Simulation

```bash
vsim +access+r work.top
```

**Flag explanation:**

| Flag                            | Purpose                                      |
|---------------------------------|----------------------------------------------|
| `+access+r`                     | Enable read access to all signals for traces |
| `work.top`                      | Simulates the `top` module in `work` library |

### Step 6 — Start the Simulation

Once in the simulator console, run:

```
run -all
```

### Step 6 — (Optional) View Waveform

```
wave /top/*
run -all
```

Or open the generated VCD file in any waveform viewer:
```bash
# The simulation generates dump.vcd for waveform analysis
```

---

### 🔄 Quick Run (All Steps Combined)

```bash
cd /home/priyal/RAL
vlib work
vlog -dbg -uvmver 1800.2-2020 +incdir+APB +incdir+DUT +incdir+ral tb.sv
vsim +access+r work.top
run -all
```

---

