# AMBA APB Slave Implementation using Verilog HDL

## 1. Overview

This project implements an AMBA Advanced Peripheral Bus (APB) slave module using Verilog HDL. The design supports memory-mapped register read and write operations, byte-level write control, wait-state generation, and invalid-address error handling.

## AMBA APB Protocol

The Advanced Peripheral Bus (APB) is part of ARM's AMBA (Advanced Microcontroller Bus Architecture) family of protocols. It is designed for low-bandwidth, low-power peripheral communication in System-on-Chip (SoC) designs.

APB uses a simple, synchronous interface with a two-phase transfer mechanism:

- **Setup Phase:** The master selects a peripheral using PSEL and provides the address and control signals.
- **Access Phase:** The master asserts PENABLE, and the slave completes the transfer when PREADY is asserted.

Key APB signals include:

- `PCLK` – APB clock
- `PRESETn` – Active-low reset
- `PSEL` – Peripheral select
- `PENABLE` – Access phase control
- `PWRITE` – Read/write control
- `PADDR` – Address bus
- `PWDATA` – Write data bus
- `PRDATA` – Read data bus
- `PREADY` – Transfer completion indication
- `PSLVERR` – Transfer error indication
## 2. Features

- Two 32-bit memory-mapped registers.
- Address-based read and write operations.
- Byte-level write control using the PSTRB signal.
- Counter-based wait-state generation using PREADY.
- Invalid-address error handling using PSLVERR.
- Testbench developed to act as an APB master for functional verification.

## 3. Register Map

| Address | Register | Description |
|---|---|---|
| 0x00 | Register 0 | 32-bit read/write register |
| 0x04 | Register 1 | 32-bit read/write register |

## 4. APB Transaction Flow

The slave follows the basic APB transfer sequence:

1. **Idle:** No active transfer.
2. **Setup:** PSEL is asserted and PENABLE remains low.
3. **Access:** PENABLE is asserted. The slave completes the transfer when PREADY is high.
4. **Wait States:** Counter-based logic delays completion of the access phase until the slave is ready.

## 5. Verification

A Verilog testbench was developed to act as an APB master and verify the following operations:

- Full-word write and readback of Register 0.
- Partial write using PSTRB.
- Full-word write and readback of Register 1.
- Invalid-address write operation.
- Invalid-address read operation.
- Transaction completion through PREADY.

The testbench compares expected read data against actual read data and checks PSLVERR for invalid-address accesses.

## 6. Simulation Results

Simulation was performed using AMD Vivado.

### 6.1 Console Results

The console output shows the execution of the testbench, including register read/write operations, partial writes, and invalid-address error checks.

![Console Results](simulation/console_results.png)

### 6.2 Waveform Analysis

**Waveform 1**

![Waveform 1](simulation/waveform1.png)

**Waveform 2**

![Waveform 2](simulation/waveform2.png)

**Waveform 3**

![Waveform 3](simulation/waveform3.png)

**Waveform 4**

![Waveform 4](simulation/waveform4.png)

## 7. Tools and Technologies

- Verilog HDL
- AMD Vivado
- AMBA APB Protocol
- RTL Design and Simulation

## 8. Repository Structure

```text
APB-Slave-Verilog/
│
├── RTL/
│   └── apb_verilog_rtl.v
│
├── Testbench/
│   └── apb_master_as_testbench.v
│
├── simulation/
│   ├── console_results.png
│   ├── waveform1.png
│   ├── waveform2.png
│   ├── waveform3.png
│   └── waveform4.png
│
└── README.md
```