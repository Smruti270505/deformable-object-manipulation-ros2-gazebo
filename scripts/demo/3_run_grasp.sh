#!/bin/bash
if [ -x ~/grasp5.sh ]; then G=~/grasp5.sh; else G=~/grasp4.sh; echo "(grasp5.sh not found, using grasp4.sh)"; fi
P=$(ign model -m deformable_object -p 2>/dev/null | grep -A1 XYZ | tail -1 | tr -d '[]')
X=$(echo $P | awk '{print $1}')
if python3 -c "import sys; sys.exit(0 if abs(float('$X')+0.5407)<0.03 else 1)" 2>/dev/null; then
  echo "Object is in start position ($P). Running grasp..."
  $G 2>&1 | grep -v -E "getifaddrs|disc-zmq" | tee ~/grasp_results_live.txt
else
  echo "Object is NOT in the start position ($P). In tab 1: Ctrl+C, type startsim, wait for 'activated gripper_controller', then run grasp again."
fi
