import os

from launch import LaunchDescription
from launch.actions import (IncludeLaunchDescription, TimerAction,
                            RegisterEventHandler)
from launch.event_handlers import OnProcessExit
from launch.launch_description_sources import PythonLaunchDescriptionSource
from launch_ros.actions import Node
from ament_index_python.packages import get_package_share_directory


def generate_launch_description():

    robot_file = os.path.expanduser(
        '~/deformable_robot_ws/src/deformable_robot/urdf/deformable_robot.urdf'
    )

    world_file = os.path.expanduser(
        '~/deformable_robot_ws/src/deformable_robot/worlds/deformable_world.sdf'
    )

    with open(robot_file, 'r') as file:
        robot_description = file.read()

    gazebo = IncludeLaunchDescription(
        PythonLaunchDescriptionSource(
            os.path.join(
                get_package_share_directory('ros_gz_sim'),
                'launch',
                'gz_sim.launch.py'
            )
        ),
        launch_arguments={
            'gz_args': '-r --render-engine ogre ' + world_file
        }.items()
    )

    robot_state_publisher = Node(
        package='robot_state_publisher',
        executable='robot_state_publisher',
        parameters=[
            {
                'robot_description': robot_description,
                'use_sim_time': True
            }
        ],
        output='screen'
    )

    spawn_robot = Node(
        package='ros_gz_sim',
        executable='create',
        arguments=[
            '-topic', 'robot_description',
            '-name', 'deformable_robot',
            '-x', '-1.0',
            '-y', '0',
            '-z', '0.825'
        ],
        output='screen'
    )

    joint_state_broadcaster_spawner = Node(
        package='controller_manager',
        executable='spawner',
        arguments=['joint_state_broadcaster',
                   '--controller-manager', '/controller_manager',
                   '--controller-manager-timeout', '60'],
        output='screen'
    )

    arm_controller_spawner = Node(
        package='controller_manager',
        executable='spawner',
        arguments=['arm_controller',
                   '--controller-manager', '/controller_manager',
                   '--controller-manager-timeout', '60'],
        output='screen'
    )

    # Start arm_controller only after the broadcaster spawner has finished
    start_arm_after_jsb = RegisterEventHandler(
        OnProcessExit(
            target_action=joint_state_broadcaster_spawner,
            on_exit=[arm_controller_spawner]
        )
    )

    gripper_controller_spawner = Node(
        package='controller_manager',
        executable='spawner',
        arguments=['gripper_controller',
                   '--controller-manager', '/controller_manager',
                   '--controller-manager-timeout', '60'],
        output='screen'
    )

    start_gripper_after_arm = RegisterEventHandler(
        OnProcessExit(
            target_action=arm_controller_spawner,
            on_exit=[gripper_controller_spawner]
        )
    )

    return LaunchDescription([
        gazebo,
        robot_state_publisher,

        TimerAction(
            period=3.0,
            actions=[spawn_robot]
        ),

        TimerAction(
            period=6.0,
            actions=[joint_state_broadcaster_spawner]
        ),

        start_arm_after_jsb,
        start_gripper_after_arm
    ])
