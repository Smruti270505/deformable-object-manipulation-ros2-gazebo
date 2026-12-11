#!/bin/bash
source ~/deformable_robot_ws/install/setup.bash
rm -f ~/carry_offset.txt
A(){ ros2 topic pub --once /arm_controller/joint_trajectory trajectory_msgs/msg/JointTrajectory "{joint_names: [joint1, joint2], points: [{positions: [$1, $2], time_from_start: {sec: $3}}]}" >/dev/null 2>&1; sleep $(($3+1)); }
AB(){ (ros2 topic pub --once /arm_controller/joint_trajectory trajectory_msgs/msg/JointTrajectory "{joint_names: [joint1, joint2], points: [{positions: [$1, $2], time_from_start: {sec: $3}}]}" >/dev/null 2>&1 &) ; sleep 1; }
G(){ ros2 topic pub --once /gripper_controller/joint_trajectory trajectory_msgs/msg/JointTrajectory "{joint_names: [finger_left_joint, finger_right_joint], points: [{positions: [$1, $1], time_from_start: {sec: $2}}]}" >/dev/null 2>&1; sleep $(($2+1)); }
S(){ ign model -m deformable_object -p 2>/dev/null | grep -A1 XYZ | tail -1; }
echo "=== Grasp4 (simplified carried grasp) $(date)"
echo "1 open + pre";  G 0 2; A 0.2763 2.5742 8
echo "2 descend";     A 0.4112 2.5635 3; A 0.5234 2.5473 3; A 0.6116 2.5300 3
echo "BEFORE lift strip:"; S
echo "3 close fingers"; G 0.02 3
echo "4 lift (carry)"; AB 0.2541 2.5750 10; python3 ~/carry.py 0.6116 2.5300 0.2541 2.5750 10
echo "AFTER lift strip (success if z > 0.95):"; S
echo "5 hold 4 s";    python3 ~/carry.py 0.2541 2.5750 0.2541 2.5750 4
echo "AFTER hold strip:"; S
echo "6 lower + release"; AB 0.6116 2.5300 8; python3 ~/carry.py 0.2541 2.5750 0.6116 2.5300 8; G 0 3
echo "7 retreat";     A 0.5234 2.5473 3; A 0.4112 2.5635 3; A 0.2763 2.5742 4; A 0 0 6
echo "FINAL strip:"; S
