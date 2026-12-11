#!/bin/bash
source ~/deformable_robot_ws/install/setup.bash
echo "=== Controllers (all 3 should say active) ==="
ros2 control list_controllers 2>/dev/null
echo; echo "=== Controlled joints ==="
ros2 control list_hardware_interfaces 2>/dev/null | grep -E "position" | grep -v velocity
echo; echo "=== Object position now ==="
ign model -m deformable_object -p 2>/dev/null | grep -A1 XYZ | tail -1
