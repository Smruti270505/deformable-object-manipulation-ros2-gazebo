#!/bin/bash
source ~/deformable_robot_ws/install/setup.bash
getx() { ign model -m deformable_object -p | grep -A1 "Pose" | tail -1 | tr -d '[]' | awk '{print $1}'; }
echo "trial,x_before,x_after,push_m" > ~/push_results.csv
for i in 1 2 3 4 5; do
  ign service -s /world/deformable_world/set_pose --reqtype ignition.msgs.Pose --reptype ignition.msgs.Boolean --timeout 3000 --req 'name: "deformable_object", position: {x: 0.6, y: 0, z: 0.87}' > /dev/null
  sleep 2
  b=$(getx)
  ros2 topic pub --once /arm_controller/joint_trajectory trajectory_msgs/msg/JointTrajectory "{joint_names: ['joint1', 'joint2'], points: [{positions: [0.95, 1.39], time_from_start: {sec: 6}}, {positions: [1.08, 1.09], time_from_start: {sec: 14}}, {positions: [0.95, 1.39], time_from_start: {sec: 22}}, {positions: [0.0, 0.0], time_from_start: {sec: 28}}]}" > /dev/null
  sleep 30
  a=$(getx)
  d=$(awk -v a=$a -v b=$b 'BEGIN{printf "%.4f", a-b}')
  echo "$i,$b,$a,$d" | tee -a ~/push_results.csv
done
awk -F, 'NR>1{s+=$4; ss+=$4*$4; n++} END{m=s/n; printf "RESULT: mean push = %.4f m, std = %.4f m over %d trials\n", m, sqrt(ss/n-m*m), n}' ~/push_results.csv
