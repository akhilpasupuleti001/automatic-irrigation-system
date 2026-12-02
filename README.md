# Automatic Irrigation System — Digital Design Project

A digital logic controller that decides **when to water a field** and **for how long**, using rain, soil-moisture and crop-water-requirement inputs.

- **Phase 1:** combinational control logic, derived with a truth table and a 5-variable K-map, written in **Verilog** and simulated in **Xilinx Vivado**.
- **Phase 2:** a sequential extension with an **m:ss countdown timer (1–5 min)**, an **Idle / Run / Done state machine** and **7-segment displays**, built from 74-series logic ICs on four breadboards in **Tinkercad**.

Course project, Digital Design, B.Tech Electrical Engineering, **IIT Jammu** (2026).

| Team member | Roll no. |
|---|---|
| Harsh Kumar | 2024UEE0139 |
| Sayani Neogi | 2024UEE0136 |
| **Pasupuleti Akhil** | 2024UEE0140 |
| Aman Meena | 2024UEE0143 |

---

## Repository layout

```
rtl/irrigation_code.v          Phase 1 control logic (module smart_irrigation)
sim/irrigation_simulation.v    Testbench (waveform sequence + exhaustive self-check)
images/                        Truth table, K-map, timing diagrams, Phase 2 circuit
docs/Phase1_Final_Report.pdf   Phase 1 report
docs/Phase2_Circuit_Notes.pdf  Phase 2 breadboard circuit, board by board
docs/Components_List.pdf       IC / component bill of materials
docs/*.pptx                    Presentations
```

---

## Phase 1 — Combinational control logic

### Inputs and output

| Signal | Meaning | 0 | 1 |
|---|---|---|---|
| P | Rain prediction | not predicted | predicted |
| C | Confirmed rain | not confirmed | confirmed |
| A, B | Crop water requirement | see below | see below |
| M | Soil moisture | dry | moist |
| **F** | **Irrigation valve** | **OFF** | **ON** |

| A | B | Water requirement |
|---|---|---|
| 0 | 0 | Very low |
| 0 | 1 | Low |
| 1 | 0 | Medium |
| 1 | 1 | High |

![Input pattern](images/input_pattern.png)

### Truth table (X = don't care)

| P | C | A | B | M | F |
|---|---|---|---|---|---|
| X | 0 | X | X | X | 0 |
| X | 1 | 0 | 0 | X | 0 |
| X | 1 | 0 | 1 | 0 | 1 |
| X | 1 | 0 | 1 | 1 | 0 |
| X | 1 | 1 | 0 | X | 1 |
| X | 1 | 1 | 1 | X | 1 |

### K-map minimisation

```
F = Σm(10, 12, 13, 14, 15, 26, 28, 29, 30, 31)

F = C · (A + B · M')
```

P drops out of the minimised expression because every minterm appears for both P = 0 and P = 1.

![K-map](images/kmap.png)

### Gate-level circuit

```
 M ──[NOT]── M' ──┐
                  [AND]── B·M' ──┐
 B ───────────────┘              [OR]── A + B·M' ──┐
 A ──────────────────────────────┘                 [AND]── F
 C ────────────────────────────────────────────────┘
```

4 gates: 1 NOT, 2 AND, 1 OR.

### Verilog and simulation

- [`rtl/irrigation_code.v`](rtl/irrigation_code.v): gate-level `smart_irrigation` module.
- [`sim/irrigation_simulation.v`](sim/irrigation_simulation.v): `tb_smart_irrigation`. It drives the same 10 ns sequence shown in the Vivado waveform below, then checks all 32 input combinations against the K-map and prints `PASS` / `FAIL`.

**Run in Vivado:** add `rtl/irrigation_code.v` as a design source and `sim/irrigation_simulation.v` as a simulation source, set `tb_smart_irrigation` as the simulation top, then run *Behavioral Simulation*.

**Run with Icarus Verilog:**
```bash
iverilog -o irrigation_tb rtl/irrigation_code.v sim/irrigation_simulation.v
vvp irrigation_tb
```

Expected timing diagram:

![Expected timing diagram](images/timing_diagram_expected.png)

Vivado behavioral simulation:

![Vivado waveform](images/vivado_waveform.png)

---

## Phase 2 — Countdown timer and state machine (Tinkercad breadboard build)

Phase 2 turns the yes/no decision into a **timed watering cycle**:

- When watering is needed, the valve LED turns **ON** and a 3-digit **m:ss** display counts down from a start time chosen by the inputs.
- At **0:00** the valve turns **OFF** and stays off until reset.
- If rain starts mid-cycle, the valve shuts off **immediately** and the timer clears.

In Phase 2, C = 1 means it is raining, so the watering condition becomes **F = C' · (A + B · M')**.

| C (rain) | A B (crop need) | M (soil) | Condition | Start time | Valve |
|---|---|---|---|---|---|
| 0 | 1 1 | 0 | High need, dry soil | 5:00 | ON until 0:00 |
| 0 | 1 1 | 1 | High need, moist soil | 4:00 | ON until 0:00 |
| 0 | 1 0 | 0 | Medium need, dry soil | 3:00 | ON until 0:00 |
| 0 | 1 0 | 1 | Medium need, moist soil | 2:00 | ON until 0:00 |
| 0 | 0 1 | 0 | Low need, dry soil | 1:00 | ON until 0:00 |
| 0 | 0 1 | 1 | Low need, already moist | — | OFF (Idle) |
| 0 | 0 0 | X | Very low need | — | OFF (Idle) |
| 1 | X X | X | Raining | — | OFF (cut-off) |

### Circuit

![Phase 2 Tinkercad circuit](images/phase2_tinkercad_circuit.png)

| Board | Function | Main ICs |
|---|---|---|
| **A** (top-left) | Input switches, watering logic F, start-minute bits K2 K1 K0, **Idle / Run / Done** state flip-flops | 74HC04, 74HC08, 74HC11, 74HC32, 74HC74 |
| **B** (bottom-left) | 10 D flip-flops holding the live m:ss count (sec-units 0–9, sec-tens 0–5, minutes 0–5), plus zero detection | 5 × 74HC74, 74HC02, 74HC27 |
| **C** (bottom-right) | Next-state logic for the down-counter, preloading 1–5 minutes while Idle, stop at 0:00 (signal Z) | 2 × 74HC08, 74HC11, 3 × 74HC32 |
| **D** (top-right) | BCD → 7-segment decoding for three common-cathode displays | 3 × CD4511, 74HC08 |

Key design points:

- **3-state controller.** Two D flip-flops (RUN, DONE) encode Idle = 00, Run = 10 and Done = 01. Without the Done state, the counter would reload at 0:00 and loop forever.
- **Glitch-free countdown.** Next-state AND/OR logic is set up before each clock edge, so the digits step 9 → 8 → … → 0 → 9 cleanly.
- **Preload in Idle.** In Idle, OR gates drive the flip-flops' asynchronous active-low preset/clear pins so the minutes flip-flops load K2 K1 K0 and the seconds clear to :00.
- **Zero detect.** NOR gates detect zero on each digit, and a 3-input AND gives Z = 1 at 0:00, which gates the clock off and moves the controller to Done.
- **Clock.** A 0–5 V square wave from a function generator (10 Hz in simulation so the display ticks about once per real second), with a +5 V bench supply drawing about 85–89 mA.

Tinkercad has no 74192 down-counter or 7447 driver, so the counter is built from 74HC74 D flip-flops and gates, and CD4511 decoders drive the displays. The paper design uses 74192 and 7447; see [`docs/Components_List.pdf`](docs/Components_List.pdf).

Full board-by-board wiring notes and the wire colour guide are in [`docs/Phase2_Circuit_Notes.pdf`](docs/Phase2_Circuit_Notes.pdf).

---

## Skills demonstrated

Boolean algebra · truth tables · 5-variable K-maps · gate-level Verilog · testbenches and self-checking simulation · Xilinx Vivado · sequential logic and D flip-flops · finite state machines · BCD counters · 7-segment decoding · breadboard prototyping with 74-series ICs
