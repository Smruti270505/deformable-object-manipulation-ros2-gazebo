#!/bin/bash
source /opt/ros/humble/setup.bash
source ~/deformable_robot_ws/install/setup.bash
A(){ ros2 topic pub --once /arm_controller/joint_trajectory trajectory_msgs/msg/JointTrajectory "{joint_names: [joint1, joint2], points: [{positions: [$1, $2], time_from_start: {sec: $3}}]}" >/dev/null 2>&1; sleep $(($3+1)); }
GR(){ ros2 topic pub --once /gripper_controller/joint_trajectory trajectory_msgs/msg/JointTrajectory "{joint_names: [finger_left_joint, finger_right_joint], points: [{positions: [0.0, $1], time_from_start: {sec: $2}}]}" >/dev/null 2>&1; sleep $(($2+1)); }
S(){ ign model -m deformable_object -p 2>/dev/null | head -12; }
IK(){ python3 -c "
import math
x=0.4593; z=$1-1.025; L1=0.8; L2=0.7
c=(x*x+z*z-L1*L1-L2*L2)/(2*L1*L2); b=math.acos(c)
a=math.atan2(x,z)-math.atan2(L2*math.sin(b),L1+L2*math.cos(b))
print(round(a,4),round(b,4))"; }
P(){ ign topic -e -t /world/deformable_world/dynamic_pose/info -n 1 2>/dev/null | grep -A8 -E 'name: "(finger_left|finger_right|link2)"' | grep -E "name|z:"; }
echo "== controllers"; ros2 control list_controllers
echo "== before"; S
GR 0 2
A 0 0 4
A $(IK 1.15) 8
for z in 1.10 1.06 1.03 1.00 0.97 0.94; do A $(IK $z) 4; done
A $(IK 0.91) 5
sleep 2
echo "== at grasp (before pinch)"; S; P
GR 0.08 8; sleep 3
echo "== after pinch"; S; P
A $(IK 1.15) 8
echo "== lifted (success if z > 0.90)"; S
sleep 4
for z in 1.00 0.97 0.94 0.91; do A $(IK $z) 4; done
GR 0 4
for z in 1.03 1.06 1.10 1.15; do A $(IK $z) 3; done
A 0 0 6
echo "== final"; S
