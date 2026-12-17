# FPGA Quick Guide (for Software / ML Engineers)

Simple, short, straight-to-the-point cheat sheet.

---

## 1. Software vs. Hardware

- **`module`** = like a `class` or `nn.Module`. It defines a circuit block with input and output pins.
- **`counter dut (...)`** = creates one real copy of that circuit ("Device Under Test").
- **`always @(posedge clk)`** = runs on every rising clock tick (`0 → 1`). In real hardware, this becomes flip-flops (memory) that save a new value every tick.
- **`<=` (nonblocking)** = always use this inside `always @(posedge clk)`. All flip-flops read the old value first, then update together at the same time.
- **`counter.v`** = the real hardware circuit (production code).
- **`tb_counter.v`** = the test file (unit test). It fakes the clock, checks outputs, and saves waveforms. Never goes onto an FPGA.

---

## 2. Files & Tools

Flow: **Write `.v` → Compile with `iverilog` → Run with `vvp` → View in `surfer`**

- **`.v`** — Verilog code file (`.sv` = SystemVerilog).
- **`.vvp`** — Compiled simulation file made by `iverilog`. Do not edit.
- **`.vcd`** — **Value Change Dump**. A log of when signals change value. Open it in Surfer to see waves.
- **`iverilog`** — Compiles `.v` files into `.vvp`.
- **`vvp`** — Runs `.vvp`, prints `PASS`/`FAIL`, and creates `.vcd`.
- **`surfer`** — Waveform viewer app for `.vcd` files.

---

## 3. Testbench (`tb_counter.v`) Keywords

- `` `timescale 1ns / 1ps `` — `#1` means 1 nanosecond; precision is 1 picosecond.
- `$timeformat(-9, 0, " ns", 0)` — Print timestamps in nanoseconds (`-9` = $10^{-9}$ sec).
- **`reg`** (in testbench) — Inputs you control (`clk`, `rst`, `ce`).
- **`wire`** (in testbench) — Outputs coming out of your circuit (`q`).
- **`always #5 clk = ~clk;`** — Flips the clock every 5 ns (10 ns full cycle = 100 MHz).
- **`@(posedge clk)`** — Wait for clock to go `0 → 1` (circuit updates here).
- **`@(negedge clk)`** — Wait for clock to go `1 → 0` (safe time to change inputs).
- **`#1;`** — Wait 1 ns after the clock edge so the new output settles before checking.
- **`!==`** — Strict "not equal". Also catches unknown (`x`) or floating (`z`) values.
- **`$dumpfile` / `$dumpvars`** — Records signals to `build/counter.vcd`.
- **`$display`** — Like `print()`.
- **`$finish` / `$fatal`** — Stops the simulation (otherwise the clock runs forever).

---

## 4. `Makefile` Commands

```bash
source ~/.zshrc   # Load OSS CAD Suite PATH (only needed in old terminals)
cd week1
make sim          # Compile + run testbench (iverilog + vvp)
make wave         # Open build/counter.vcd in Surfer
make clean        # Delete build/ folder
```

- **`.PHONY`** — Tells `make` that `sim`, `wave`, and `clean` are commands, not filenames.

---

## 5. Week 1 Practice

- **Interactive visual:** Open [docs/counter_visualizer.html](docs/counter_visualizer.html) in any browser (`open docs/counter_visualizer.html`) to step the clock and watch the muxes and flip-flop live.
1. Run `make sim` and `make wave`. Check `rst = 1`, `ce = 0` (hold), and `F → 0` rollover in Surfer.
2. Break [week1/counter.v](week1/counter.v) on purpose (e.g. change `if (rst)` to `if (!rst)`), run `make sim`, and see it fail. Fix it back.
3. Try adding a `dir` pin (`1` = count up, `0` = count down) or a `load` pin.
