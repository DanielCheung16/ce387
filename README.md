# CE387: Advanced Digital System Design with FPGAs - Labs

This repository contains the laboratory assignments for the CE387 course, focusing on the systematic design of advanced digital systems using Field-Programmable Gate Arrays (FPGAs). The labs cover the complete design flow from high-level software models to optimized hardware streaming architectures.

## Toolchain & Environment

The following tools are used for simulation, verification, and synthesis:

*   **Simulation & Verification**: [Questa Sim 2019.3_2](https://www.mentor.com/products/fpga/questasim) (Mentor Graphics / Siemens EDA)
    *   Used for RTL simulation, gate-level simulation, and UVM-based verification.
*   **Synthesis & Implementation**: [Synopsys Synplify Premier O-2018.09-SP1](https://www.synopsys.com/implementation-and-signoff/fpga-based-design/synplify-premier.html)
    *   Used for logic synthesis and generating board-specific implementation files.

## Hardware Specifications

The designs are targeted for the following hardware platform:

*   **FPGA Model**: Intel Cyclone IV E **EP4CE115**
*   **Development Board**: **Terasic DE2-115**

## Lab Overview

### [Lab 1: Fibonacci](./lab1_Fibonacci)
*   **Function**: Implements a hardware module to calculate Fibonacci numbers.
*   **Key Files**: `fibonacci.sv`, `fibonacci_tb.sv`.

### [Lab 2: Matrix Multiplication](./lab2_Matrix_Mul)
*   **Function**: Implements a streaming systolic array for fixed-point matrix multiplication.
*   **Structure**: `sv/` (RTL), `sim/` (Questa scripts), `syn/` (Synplify project).

### [Lab 3: Motion Detection](./lab3_Motion_Detection)
*   **Function**: A HW/SW co-design project implementing a video motion detection algorithm.
*   **Structure**: `sv/` (RTL), `sim/`, `syn/`, `source/` (C/C++ models).

### [Lab 4: Edge Detection](./lab4_Edge_Detection)
*   **Function**: Implementation of the Sobel Edge Detection operator for image processing.
*   **Structure**: `sv/`, `sim/`, `syn/`, `uvm/` (UVM verification environment).

### [Lab 5: UDP Parser](./lab5_UDP_Parser)
*   **Function**: A networking lab focused on parsing UDP/IP packet headers in hardware.
*   **Structure**: `sv/`, `sim/`, `syn/`, `uvm/`.

### [Lab 6: CORDIC](./lab6_CORDIC)
*   **Function**: Implementation of the CORDIC (Coordinate Rotation Digital Computer) algorithm for computing trigonometric functions like sine and cosine.
*   **Structure**: `sv/`, `sim/`, `syn/`, `uvm/`.

### [Lab 7: FFT](./lab7_FFT)
*   **Function**: A high-performance Fast Fourier Transform (FFT) implementation.
*   **Structure**: `sv/`, `sim/`, `syn/`, `uvm/`, `source/` (Fixed-point C references).

### [Lab 8: DNN](./lab8_DNN)
*   **Function**: Hardware acceleration for a Deep Neural Network (DNN), focusing on optimized MAC (Multiply-Accumulate) operations.
*   **Structure**: `sv/`, `sim/`, `syn/`, `uvm/`, `source/`.

## Common Directory Structure

Most labs follow a consistent directory layout:

| Directory | Description |
| :--- | :--- |
| `sv/` | SystemVerilog RTL source code and top-level modules. |
| `sim/` | Simulation scripts (`.do` files) and simulation results. |
| `syn/` | Synthesis project files (`.prj`) and constraints. |
| `uvm/` | UVM (Universal Verification Methodology) testbench components. |
| `source/` | C/C++ golden reference models and dequantization scripts. |

---
> [!NOTE]
> Ensure you source the appropriate environment variables (e.g., `source /vol/eecs392/env/questasim.env`) before running simulations.
