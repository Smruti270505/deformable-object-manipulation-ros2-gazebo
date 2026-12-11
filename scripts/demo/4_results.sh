#!/bin/bash
echo "=============== GRASP RESULT (latest run) ==============="
cat ~/grasp_results_live.txt 2>/dev/null || cat ~/grasp5_results.txt 2>/dev/null || cat ~/grasp4_results.txt 2>/dev/null || echo "(no grasp results file found)"
echo; echo "=============== PUSH TEST: rigid block, 5 trials ==============="
column -s, -t ~/push_results.csv 2>/dev/null
echo; echo "=============== STIFFNESS STUDY: bend angle vs spring stiffness ==============="
python3 - << 'PY'
import os
p=os.path.expanduser('~/sag_results.csv')
print("stiffness(N*m/rad)  hinge1   hinge2   hinge3   hinge4   (rad; bigger = more bent)")
for l in open(p).read().splitlines()[1:]:
    f=l.split(',')
    try: print("%-19s %-8.3f %-8.3f %-8.3f %-8.3f"%(f[0],*[float(v) for v in f[1:5]]))
    except Exception: pass
PY
