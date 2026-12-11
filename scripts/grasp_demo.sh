#!/bin/bash
source ~/deformable_robot_ws/install/setup.bash
OUT=~/grasp_results.txt
arm()  { ros2 topic pub --once /arm_controller/joint_trajectory trajectory_msgs/msg/JointTrajectory "{joint_names: ['joint1', 'joint2'], points: [{positions: [$1, $2], time_from_start: {sec: $3}}]}" > /dev/null; }
grip() { ros2 topic pub --once /gripper_controller/joint_trajectory trajectory_msgs/msg/JointTrajectory "{joint_names: ['finger_left_joint', 'finger_right_joint'], points: [{positions: [$1, $1], time_from_start: {sec: $2}}]}" > /dev/null; }
pos()  { ign model -m deformable_object -p | grep -A1 "Pose" | tail -1 | tr -d '[]' | awk '{print $1, $2, $3}'; }
{
echo "=== Grasp demo $(date) ==="
echo "1/8 open gripper, move above strip";  grip 0.0 1;        arm 0.2763 2.5742 8; sleep 10
echo "2/8 descend";                          arm 0.4112 2.5635 3; sleep 4; arm 0.5234 2.5473 3; sleep 4; arm 0.6116 2.5300 4; sleep 6
echo "BEFORE lift (x y z of middle block): $(pos)"
echo "3/8 close gripper";                    grip 0.05 3; sleep 5
echo "4/8 lift";                             arm 0.2541 2.5750 6; sleep 8
echo "AFTER lift (x y z):  $(pos)"
echo "hinge angles while lifted (rad):"
ign topic -e -t /world/deformable_world/model/deformable_object/joint_state -n 1 | grep -E "name: \"hinge|position:" | paste - - | awk '{print "  ", $2, $4}'
echo "5/8 hold 4 s"; sleep 4
echo "AFTER hold (x y z):  $(pos)"
echo "6/8 lower and release";                arm 0.6116 2.5300 6; sleep 8; grip 0.0 2; sleep 3
echo "7/8 retreat";                          arm 0.2763 2.5742 6; sleep 7; arm 0.0 0.0 8; sleep 9
echo "8/8 done. Final object (x y z): $(pos)"
} 2>&1 | tee "$OUT"
echo "Saved to $OUT"
