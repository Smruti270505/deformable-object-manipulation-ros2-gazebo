#!/bin/bash
source ~/deformable_robot_ws/install/setup.bash
echo "--- Resetting object to x=0.6 ---"
ign service -s /world/deformable_world/set_pose --reqtype ignition.msgs.Pose --reptype ignition.msgs.Boolean --timeout 3000 --req 'name: "deformable_object", position: {x: 0.6, y: 0, z: 0.87}'
sleep 2
echo "--- Object BEFORE push ---"
ign model -m deformable_object -p | grep -A2 "Pose"
ros2 topic pub --once /arm_controller/joint_trajectory trajectory_msgs/msg/JointTrajectory "{joint_names: ['joint1', 'joint2'], points: [{positions: [0.95, 1.39], time_from_start: {sec: 6}}, {positions: [1.08, 1.09], time_from_start: {sec: 14}}, {positions: [0.95, 1.39], time_from_start: {sec: 22}}, {positions: [0.0, 0.0], time_from_start: {sec: 28}}]}"
echo "--- Running demo (30 s) ---"
sleep 30
echo "--- Object AFTER push ---"
ign model -m deformable_object -p | grep -A2 "Pose"
