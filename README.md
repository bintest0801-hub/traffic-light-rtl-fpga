\# Traffic Light Controller – RTL \& FPGA (Verilog, Vivado)



Verilog RTL design, testbench verification and FPGA implementation of a three-mode traffic light controller for a two-direction (A/B) intersection.



University course project — \*Digital IC Design\*, Hanoi University of Industry (HaUI). Team of 3.



The same RTL was later taken through ASIC synthesis and place \& route (GPDK045, Genus + Innovus):

\[traffic-light-physical-design](https://github.com/bintest0801-hub/traffic-light-physical-design)



\## Functionality



| Mode | Behavior |

|---|---|

| \*\*Normal\*\* | 4-phase cycle, 30 / 6 / 24 / 6 clock cycles |

| \*\*Sensor\*\* | Green time extended (50 / 44 cycles) when the sensor is active |

| \*\*Night\*\* | Both directions blink yellow (when `hour < 6` or `hour >= 23`) |



\- Inputs: `clk`, `rst\_n`, `hour\[4:0]`, `sensor\_A`, `sensor\_B` (9 pins). Outputs: red / yellow / green for A and B (6 pins)

\- External inputs synchronized with 2 flip-flops

\- Asynchronous, active-low reset



\## Architecture



Control Unit – Datapath partitioning:



| Module | Role |

|---|---|

| `traffic\_light\_top` | Top level: synchronizers, control unit, datapaths, decoder |

| `control\_unit` | 5-state FSM selecting the operating mode and phase |

| `dp\_normal` | Datapath for the normal 4-phase cycle |

| `dp\_sensor` | Datapath for sensor mode (extended green) |

| `dp\_night` | Datapath for night mode (blinking yellow) |

| `datapath\_timer` | Shared down-counter for phase durations |

| `light\_decoder` | Maps state to the 6 light outputs |



\## Verification



Ten directed testbenches in \[`tb/`](tb/), written to cover corner cases of the sensor and day/night logic. Results were checked by waveform inspection in the Vivado simulator (each testbench dumps a VCD) and demonstrated live.



| Testbench | Scenario |

|---|---|

| `tb\_t1` | Day mode, two full cycles, reset in the middle of a cycle and restart |

| `tb\_t2` | Night mode with sensor A / B / both toggled, 1-cycle pulse, reset during the night |

| `tb\_t3\_1` | Sensor A raised in the A-green phase at different times: mid-phase, just before the end (in time / too late), start of phase, 1-cycle pulse |

| `tb\_t3\_2` | Sensor raised during yellow or red phases, held until or released before its own green |

| `tb\_t3\_3` | Sensor of one direction raised while the other direction is green |

| `tb\_t3\_4` | Both sensors raised at the same time |

| `tb\_t4` | Day-to-night switch during different phases (A green, B green, exactly at a phase change, A yellow) |

| `tb\_t4\_1` | Extended green combined with a switch to night mode; sensor and hour changing together |

| `tb\_t4\_2` | Start in night mode, night-to-day, sensor held across the switch, 1-cycle glitch on `hour` |

| `tb\_t5` | `hour` boundaries: 22 (day), 23 / 0 / 5 (night), 6 (day), out-of-range 24 and 31 (treated as night) |



\## FPGA Implementation



| | |

|---|---|

| Tool | Xilinx Vivado 2016.2 |

| Device | Artix-7 `xc7a35ticsg324-1L` |

| Clock | 100 MHz (10 ns period) |

| Constraints | \[`fpga/pin\_out.xdc`](fpga/pin\_out.xdc) |



| Resource | Used | Available |

|---|---|---|

| Slice LUTs | 50 (0.24 %) | 20800 |

| Flip-flops | 34 (0.08 %) | 41600 |

| Slices | 17 (0.21 %) | 8150 |

| Bonded IOB | 15 (7.14 %) | 210 |

| BUFG | 1 | 32 |

| BRAM / DSP | 0 | — |



Setup timing at 100 MHz after implementation: worst slack \*\*+6.163 ns\*\* (met).

Full reports: \[`fpga/reports/`](fpga/reports/).



\## Repository Structure



```

.

├── rtl/            # Verilog source

├── tb/             # Directed testbenches

├── fpga/

│   ├── pin\_out.xdc # Pin constraints

│   └── reports/    # Utilization, timing, power reports

└── docs/           # Schematic (PDF)

```

