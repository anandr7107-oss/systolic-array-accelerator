# Parameterized $N \times N$ Output-Stationary Systolic Array Accelerator

A hardware-verified, parameterized $N \times N$ output-stationary systolic array matrix multiplication accelerator in Verilog HDL, targeted for the **Xilinx Zynq-7020 ZedBoard (`xc7z020clg484-1`)** at **100 MHz**.

---

## 1. Conceptual Background & Hardware Design Principles

Conventional processors compute matrix multiplication ($C = A \times B$) by repeatedly fetching operands and writing partial sums back to memory, creating a severe memory-bandwidth bottleneck (the Von Neumann bottleneck). A **systolic array** solves this by replacing repeated memory accesses with a spatial 2D grid of simple Processing Elements (PEs) that pump data rhythmically from neighbor to neighbor on every clock edge.

### Core Architectural Concepts

* **Output-Stationary Dataflow:**
  Each $\text{PE}_{i,j}$ at grid coordinate $(i, j)$ is assigned to compute one specific output element, $C_{i,j} = \sum_{k=0}^{N-1} A_{i,k} \cdot B_{k,j}$. The partial sum remains stationary inside $\text{PE}_{i,j}$'s local 24-bit accumulator register across the entire operation, while input elements of $A$ flow horizontally (left-to-right) and elements of $B$ flow vertically (top-to-bottom). Because partial sums never leave the PE until computation finishes, intermediate memory traffic is completely avoided.

* **Wavefront Alignment via Input Skewing:**
  For $A_{i,k}$ and $B_{k,j}$ to arrive at $\text{PE}_{i,j}$ during the exact same clock cycle, inputs cannot enter the array simultaneously. Row $i$ of matrix $A$ must be delayed by $i$ clock cycles, and column $j$ of matrix $B$ must be delayed by $j$ clock cycles. Dedicated shift-register delay networks (`input_skewer_nxn`) stagger the incoming BRAM streams into diagonal wavefronts that sweep across the $N \times N$ mesh.

* **Deterministic $3N - 1$ Execution Latency:**
  Once `start` is asserted, feeding $N$ input slices takes $N$ cycles, propagating the wavefront from $\text{PE}_{0,0}$ to $\text{PE}_{N-1,N-1}$ across the triangular skew and array dimensions requires $2N - 1$ additional cycles, and the controller asserts `done` after exactly **$3N - 1$ compute cycles** (e.g., `5` cycles for $2 \times 2$, `11` cycles for $4 \times 4$, `23` cycles for $8 \times 8$, and `47` cycles for $16 \times 16$).

* **Compile-Time Parameterization (`parameter N`):**
  Rather than hardcoding wires for a single matrix dimension, the Phase 3 RTL uses nested Verilog `generate` loops (`genvar r, c`) to instantiate an arbitrary $N \times N$ mesh and triangular shift-register network from a single parameter change.

---

## 2. System Architecture

![System Architecture Diagram](docs/architecture_diagram.png)

### RTL Module Hierarchy

* **`phase3_top` (`rtl/phase3_nxn/phase3_top.v`):** Top-level parameterized wrapper (default `N = 4`) connecting the FSM controller, dual-matrix BRAM, horizontal/vertical skewers, and systolic mesh.
* **`systolic_controller_nxn` (`rtl/phase3_nxn/systolic_controller_nxn.v`):** Finite State Machine (FSM) managing BRAM read addressing (`mem_addr`), zero-padding flush cycles (`feed_zero`), accumulator clearing (`clear`), and completion signaling (`done`).
* **`matrix_bram_nxn` (`rtl/phase3_nxn/matrix_bram_nxn.v`):** Synchronous Block RAM storing operands $A$ and $B$ and streaming parallel 8-bit element slices per clock cycle.
* **`input_skewer_nxn` (`rtl/phase3_nxn/input_skewer_nxn.v`):** Parameterized shift-register delay lines staggering rows of $A$ and columns of $B$ by $0, 1, \dots, N-1$ clock cycles.
* **`systolic_array_nxn` (`rtl/phase3_nxn/systolic_array_nxn.v`):** Parameterized $N \times N$ 2D interconnect mesh wiring horizontal $A$ pass-through registers and vertical $B$ pass-through registers between adjacent PEs.
* **`pe` (`rtl/common/pe.v`):** Fundamental 8-bit unsigned Multiply-Accumulate (MAC) Processing Element containing registered $A$/$B$ forwarding ports and a 24-bit local accumulator.

---

## 3. Repository Structure

```text
systolic-array-accelerator/
├── README.md
├── .gitignore
├── constraints/
│   └── zedboard_timing.xdc              # 100 MHz (10.0 ns) primary clock constraint
├── docs/
│   ├── architecture_diagram.png         # Top-level RTL schematic (phase3_top, N=4)
│   ├── phase2_2x2_waveform.png          # Behavioral simulation waveform (2x2 baseline)
│   ├── phase3_4x4_waveform.png          # Behavioral simulation waveform (4x4 parameterized)
│   ├── phase3_4x4_tcl_console.png       # Vivado Tcl Console verification output (N=4)
│   ├── phase4_4x4_device_floorplan.png  # Zynq-7020 post-implementation placement (N=4)
│   └── phase4_4x4_project_summary.png   # Post-implementation timing & utilization (N=4)
├── rtl/
│   ├── common/
│   │   └── pe.v                         # Shared 8-bit MAC Processing Element
│   ├── phase2_2x2/
│   │   ├── input_skewer_2x2.v           # Fixed 2x2 input delay alignment
│   │   ├── matrix_bram_2x2.v            # Fixed 2x2 operand BRAM
│   │   ├── phase2_top.v                 # Fixed 2x2 top-level wrapper
│   │   ├── systolic_array_2x2.v         # Fixed 2x2 PE mesh
│   │   └── systolic_controller_2x2.v    # Fixed 2x2 FSM controller
│   └── phase3_nxn/
│       ├── input_skewer_nxn.v           # Parameterized NxN input delay skewer
│       ├── matrix_bram_nxn.v            # Parameterized NxN operand BRAM
│       ├── phase3_top.v                 # Parameterized NxN top-level wrapper
│       ├── systolic_array_nxn.v         # Parameterized NxN PE mesh
│       └── systolic_controller_nxn.v    # Parameterized NxN FSM controller
└── tb/
    ├── tb_systolic_2x2.v                # Standalone 2x2 array unit testbench
    ├── tb_phase2.v                      # Top-level 2x2 system testbench
    └── tb_phase3.v                      # Parameterized NxN system testbench