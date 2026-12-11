#!/bin/bash
source ~/deformable_robot_ws/install/setup.bash
mkdir -p ~/Pictures
A(){ ros2 topic pub --once /arm_controller/joint_trajectory trajectory_msgs/msg/JointTrajectory "{joint_names: [joint1, joint2], points: [{positions: [$1, $2], time_from_start: {sec: $3}}]}" >/dev/null 2>&1; sleep $(($3+1)); }
GR(){ ros2 topic pub --once /gripper_controller/joint_trajectory trajectory_msgs/msg/JointTrajectory "{joint_names: [finger_left_joint, finger_right_joint], points: [{positions: [0.0, $1], time_from_start: {sec: $2}}]}" >/dev/null 2>&1; sleep $(($2+1)); }
S(){ ign model -m deformable_object -p 2>/dev/null | grep -A1 XYZ | tail -1; }
H(){ ign topic -e -t /world/deformable_world/model/deformable_object/joint_state -n 1 2>/dev/null | grep "position:" | awk '{print $2}' | head -12 | awk '{printf "%.2f ",$1} END{print ""}'; }
SHOT(){ gnome-screenshot -f ~/Pictures/$1.png >/dev/null 2>&1; }
echo "=== Grasp5 (physical pinch of elastic rope) $(date)"
echo "1 open + pre";            GR 0 2; A 0.2763 2.5742 8
echo "2 descend";               A 0.4112 2.5635 3; A 0.5234 2.5473 3; A 0.6116 2.5300 3; SHOT 1_descended
echo "BEFORE pinch rope center:"; S
echo "BEFORE hinges (rad):"; H
echo "3 pinch (right finger presses rope into fixed jaw)"; GR 0.08 6; sleep 3; SHOT 2_pinched
echo "AFTER pinch rope center:"; S
echo "4 lift";                  A 0.4 2.7416 8; SHOT 3_lifted
echo "AFTER lift rope center (success if z > 0.90):"; S
echo "AFTER lift hinges (rad, bigger = more bent):"; H
echo "5 hold 4 s";              sleep 4; SHOT 4_hold
echo "AFTER hold rope center:"; S
echo "AFTER hold hinges (rad):"; H
echo "6 lower + release";       A 0.6116 2.5300 8; GR 0 3; SHOT 5_released
echo "7 retreat";               A 0.5234 2.5473 3; A 0.4112 2.5635 3; A 0.2763 2.5742 4; A 0 0 6
echo "FINAL rope center:"; S
echo "FINAL hinges (rad):"; H
