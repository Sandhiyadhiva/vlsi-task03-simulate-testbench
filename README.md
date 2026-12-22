# Task 03: Simulate testbench (simulated digital controller)

All data is fictional or synthetic.

## What this is
A self-checking Verilog testbench, `tb_simulate.v`, that simulates the controller from Task 02 (`controller.v`):

`q <= (NOT reset) AND enable AND input_a AND input_b` on the rising clock edge.

The testbench applies stimulus, compares the output with the expected value, prints PASS or FAIL for every check, and ends with a summary.

## Files
| File | Purpose |
|---|---|
| `controller.v` | Design under test (from Task 02) |
| `tb_simulate.v` | Testbench |
| `vectors.mem` | 16 input/expected rows made from `practice-data.csv` by `make_vectors.py` |
| `sim-log.txt` | Simulation log (evidence) |
| `validation-results.csv` | Validation table built from the log |
| `waveform.vcd` | Waveform (open with GTKWave) |
| `controller_bug.v` | Intentionally wrong design (OR instead of AND), used only to prove the testbench detects faults |
| `mutant-log.txt` | Testbench result on the buggy design (failures expected) |
| `run.sh` | Runs everything |
| `practice-data.csv`, `data-dictionary.csv`, `validation-template.csv` | Supplied inputs |

## Assumptions
1. Clock is 100 MHz (10 ns period); inputs change 1 ns after a rising edge and outputs are sampled 1 ns after the next edge.
2. Reset is synchronous and active-high, with priority over enable.
3. The output is X until the first reset edge (no initial value in the design).
4. X on an input is treated as an invalid input; the output is expected to show X, not a false 0 or 1.
5. The expected values for the 16 rows come from `practice-data.csv` (`expected_output`).

## Workflow (original to output)
`practice-data.csv` -> `make_vectors.py` -> `vectors.mem` -> `tb_simulate.v` drives `controller.v` -> `sim-log.txt` -> `validation-results.csv`

## Reproduce
Needs Python 3 and Icarus Verilog (`sudo apt install iverilog`). From this folder run: `bash run.sh`
Waveform: open `waveform.vcd` in GTKWave.

## Results (observed)
- Real design: 25 checks, 0 failures, `RESULT,ALL PASS`.
- All 16 rows of `practice-data.csv` matched (rows 1 to 16 in `sim-log.txt`).

| ID | Test | Expected | Observed | Result |
|---|---|---|---|---|
| V1 | Power-up before first clock edge | X | X | PASS |
| V2 | First reset edge clears output | 0 | 0 | PASS |
| V3 | Normal input (0 1 1 1) | 1 | 1 | PASS |
| V4 | Enable low clears output | 0 | 0 | PASS |
| V5 | Reset priority (1 1 1 1) | 0 | 0 | PASS |
| V6a | Reset between clock edges does not change q | 1 | 1 | PASS |
| V6b | Reset takes effect on next clock edge | 0 | 0 | PASS |
| V7 | Invalid input (input_b = X) | X | X | PASS |
| V8 | Recovers after valid input returns | 1 | 1 | PASS |

- Fault-detection check: with the buggy `controller_bug.v`, the same testbench reported 3 failures (`mutant-log.txt`), so the testbench does catch wrong logic.

## Limitations
- Functional (RTL) simulation only; no gate-level or timing simulation.
- Only the supplied practice data and the directed cases above are covered; the design is small enough that all 16 input combinations are tested.
- The buggy design is one example fault, not a full fault-coverage analysis.
