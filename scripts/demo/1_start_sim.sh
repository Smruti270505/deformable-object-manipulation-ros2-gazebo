#!/bin/bash
pkill -9 -f "ros2 launch"; pkill -9 -f "ign gazebo"; pkill -9 -f ruby; pkill -9 -f robot_state_publisher; pkill -9 -f "controller_manager/spawner"; ros2 daemon stop >/dev/null 2>&1
cd ~/deformable_robot_ws && source install/setup.bash
env -u WAYLAND_DISPLAY ros2 launch deformable_robot robot_gazebo.launch.py 2>&1 | grep -v -E "getifaddrs|disc-zmq" | tee ~/launch_log.txt
