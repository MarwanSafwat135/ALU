# 4-Bit Signed ALU (Structural Verilog & FPGA)

A complete **4-bit Signed Arithmetic Logic Unit (ALU)** designed from the ground up using **Structural (Gate-Level) Verilog**—without relying on built-in behavioral operators (`+`, `-`, `*`). Developed by **Team 6** for the **Digital Logic Design** course at the Faculty of Engineering, Cairo University, and synthesized on an **Intel Cyclone V FPGA** via **Quartus Prime Lite**.

---

## ✨ Key Features

- **Unified Arithmetic Unit (`add_sub_move_unit`):** Performs signed Addition, Subtraction (via Two's Complement), and Move operations using a single 4-bit Ripple Carry Adder.
- **Signed 4×4 Multiplier (`multiplier_4x4`):** Built using the **Baugh-Wooley algorithm** to compute exact 8-bit signed products purely from basic adders and logic gates.
- **Register File & Two-Address Routing:** Includes three 4-bit registers (`R0`, `R1`, `R2`) built from custom 6-NAND edge-triggered D Flip-Flops, controlled via a 2-to-4 decoder and MUX network. Supports immediate (`IMM`) values and a no-write (`Unused`) mode.
- **Hardware Decimal Display Pipeline:**
  - Converts 5-bit/8-bit Two's Complement results into Sign-Magnitude format.
  - Converts binary magnitude to BCD using the **Double Dabble (Shift-and-Add-3)** algorithm—eliminating hardware division.
  - Drives active-low **7-segment displays** with leading-zero blanking, negative sign (`-`) rendering, and a dedicated operation display (`HEX2`).
- **Registered Status Flags:** Displays **Zero (`LEDR[2]`)**, **Sign (`LEDR[1]`)**, and **Signed Overflow/Carry (`LEDR[0]`)** synchronized to the rising edge of the clock.
- **Full Gate-Level Analysis:** **900 logic gates** total (AND, OR, NOT, XOR, NAND) documented with critical-path delays and RTL Viewer schematics.

---

## 🎮 Switch Mapping (`sw[9:0]`)

| Switch | Signal | Description |
| :--- | :--- | :--- |
| `sw[1:0]` | `op_sel` | `00`: Add, `01`: Sub, `10`: Mult, `11`: Move |
| `sw[3:2]` | `op1_sel` | `00`: R0, `01`: R1, `10`: R2, `11`: Immediate (`IMM`) |
| `sw[5:4]` | `op2_sel` | `00`: R0, `01`: R1, `10`: R2, `11`: Unused (Hold state) |
| `sw[9:6]` | `imm_val` | 4-bit signed immediate input (`-8` to `+7`) |

---

## 📂 Repository Structure

```text
├── src/
│   ├── adders.v             # Half Adder, Full Adder, 4-bit Ripple Carry Adder
│   ├── arithmetic_units.v   # Add/Sub/Move unit & 4x4 Baugh-Wooley Multiplier
│   ├── mux_decoder.v        # 2:1, 4:1 MUXs (1-bit & 4-bit) & 2:4 Decoder
│   ├── registers.v          # 6-NAND D Flip-Flop & 4-bit Register
│   ├── display_unit.v       # Sign-extend, Two's Comp to Mag, Double Dabble, 7-Seg & Flags
│   └── ALU.v                # Top-level ALU integration module
├── quartus/
│   ├── ALU.qpf              # Quartus project file
│   └── ALU.qsf              # Pin assignments & project settings
└── docs/
    └── ALU_Documentation.pdf # Full circuit analysis, RTL diagrams & team workload

How to Run

1.Open quartus/ALU.qpf in Intel Quartus Prime Lite.

2.Ensure ALU is set as the Top-Level Entity.

3.Verify all .v files inside src/ are added to the project.

4.Run Compile Design (Ctrl + L).

5.Open Programmer and flash the generated .sof file onto the FPGA board.

(For full gate-level analysis, critical-path delays, demonstration sequence, and team workload distribution, see docs/ALU_Documentation.pdf.)