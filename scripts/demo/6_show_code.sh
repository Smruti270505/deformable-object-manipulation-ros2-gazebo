#!/bin/bash
cd ~/deformable_robot_ws/src/deformable_robot
echo "=== Project files ==="; ls -R . | grep -E "\.(py|urdf|sdf|yaml)$|:$" | head -30
echo; echo "=== Robot joints (URDF) ==="; grep -n "<joint name" urdf/deformable_robot.urdf
echo; echo "=== Controllers (config) ==="; cat config/controllers.yaml
echo; echo "=== Deformable object (world SDF) ==="
echo "segments:" $(grep -c '<link name="seg' worlds/deformable_world.sdf) " hinges:" $(grep -c '<joint name="hinge' worlds/deformable_world.sdf)
echo "spring stiffness:" $(grep -o 'spring_stiffness>[0-9.]*' worlds/deformable_world.sdf | head -1)
