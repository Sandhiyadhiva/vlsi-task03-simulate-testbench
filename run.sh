#!/bin/bash
# Run from this folder: bash run.sh   (needs Python 3 and Icarus Verilog)
set -e
python3 make_vectors.py
# 1) Real design: expect ALL PASS
iverilog -g2005 -Wall -o sim.vvp controller.v tb_simulate.v
vvp sim.vvp | grep -v -E "VCD|finish" | tee sim-log.txt
# 2) Deliberately buggy design: testbench must report FAILURES (proves it can detect faults)
iverilog -g2005 -o sim_bug.vvp controller_bug.v tb_simulate.v
vvp sim_bug.vvp | grep -v -E "VCD|finish" | grep -E "FAIL|SUMMARY|RESULT" > mutant-log.txt || true
cat mutant-log.txt
python3 - <<'P'
import csv
t=[l.strip().split(",",5) for l in open("sim-log.txt") if l.startswith("TEST,")]
with open("validation-results.csv","w",newline="") as f:
    w=csv.writer(f); w.writerow(["test_id","test_case","expected","observed","pass_fail","evidence"])
    for _,i,n,e,o,r in t: w.writerow([i,n,e,o,r,"sim-log.txt"])
P
