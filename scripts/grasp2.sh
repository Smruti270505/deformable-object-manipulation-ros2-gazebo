#!/bin/bash
source ~/deformable_robot_ws/install/setup.bash
A(){ ros2 topic pub --once /arm_controller/joint_trajectory trajectory_msgs/msg/JointTrajectory "{joint_names: [joint1, joint2], points: [{positions: [$1, $2], time_from_start: {sec: $3}}]}" >/dev/null 2>&1; sleep $(($3+1)); }
G(){ ros2 topic pub --once /gripper_controller/joint_trajectory trajectory_msgs/msg/JointTrajectory "{joint_names: [finger_left_joint, finger_right_joint], points: [{positions: [$1, $1], time_from_start: {sec: $2}}]}" >/dev/null 2>&1; sleep $(($2+1)); }
S(){ ign model -m deformable_object -p 2>/dev/null | grep -A1 XYZ | tail -1; }
F(){ ign topic -e -t /world/deformable_world/dynamic_pose/info -n 1 2>/dev/null | grep -A6 -E 'name: "(finger_left|finger_right)"' | grep -E 'name|x:' | tr '\n' ' '; echo; }
echo "=== Grasp2 $(date)"
echo "1 open + pre";      G 0 2; A 0.2763 2.5742 8
echo "2 descend";         A 0.4112 2.5635 3; A 0.5234 2.5473 3; A 0.5788 2.5322 3
echo "BEFORE close strip:"; S
echo "3 close slowly";    G 0.05 6; sleep 4
echo "AFTER close fingers:"; F
echo "AFTER close strip:"; S
echo "4 lift";            A 0.2541 2.5750 8
echo "AFTER lift strip (success if z about 1.0 world, i.e. > 0.95):"; S
echo "hinges:"; ign topic -e -t /world/deformable_world/model/deformable_object/joint_state -n 1 2>/dev/null | grep -E 'name|position' | tr '\n' ' '; echo
echo "5 hold 4 s";        sleep 4
echo "AFTER hold strip:"; S
echo "6 lower + release"; A 0.5788 2.5322 6; G 0 3
echo "7 retreat";         A 0.2763 2.5742 6; A 0 0 6
echo "FINAL strip:"; S
