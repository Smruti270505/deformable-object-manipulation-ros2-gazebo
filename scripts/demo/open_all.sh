#!/bin/bash
gnome-terminal --window --title="DEMO" \
 --tab --title="1 SIM" -- bash -c 'echo "Starting simulation... wait for: Configured and activated gripper_controller"; ~/demo/1_start_sim.sh; exec bash --rcfile ~/demo/rc' \
 --tab --title="2 DEMO" -- bash --rcfile ~/demo/rc2 \
 --tab --title="3 RESULTS" -- bash --rcfile ~/demo/rc3 \
 --tab --title="4 BACKUP VIDEO" -- bash --rcfile ~/demo/rc4 \
 --tab --title="5 CODE" -- bash --rcfile ~/demo/rc5
