
import json
import math
import tempfile
from pathlib import Path

from launch import LaunchDescription
from launch.actions import (
    DeclareLaunchArgument,
    ExecuteProcess,
    OpaqueFunction,
    RegisterEventHandler,
    TimerAction,
)
from launch.event_handlers import OnProcessExit, OnShutdown
from launch.substitutions import LaunchConfiguration

from launch_ros.actions import Node


# ============================================================
# SPAWN POINT HANDLING
# ============================================================

def scenario_at_spawn(scenario, spawn_file, spawn_name):
    """Apply a World Editor SpawnSphere pose to the scenario's ego vehicle."""

    from scipy.spatial.transform import Rotation

    # BeamNG items.level.json files contain one JSON object per line.
    markers = [
        json.loads(line)
        for line in Path(spawn_file).read_text(
            encoding='utf-8-sig'
        ).splitlines()
        if line.strip()
    ]

    spawns = {
        marker['name']: marker
        for marker in markers
        if marker.get('class') == 'SpawnSphere'
        and 'name' in marker
    }

    if spawn_name not in spawns:
        raise ValueError(
            f"Unknown spawn {spawn_name!r}. Available spawns: "
            f"{', '.join(sorted(spawns))}"
        )

    marker = spawns[spawn_name]

    position = marker.get('position', [])
    matrix = marker.get('rotationMatrix', [])

    if len(position) != 3 or len(matrix) != 9:
        raise ValueError(
            f"Spawn {spawn_name!r} needs position[3] "
            "and rotationMatrix[9]."
        )

    if not all(
        math.isfinite(value)
        for value in [*position, *matrix]
    ):
        raise ValueError(
            f"Spawn {spawn_name!r} contains a non-finite pose value."
        )

    # Convert the rotation matrix into a quaternion.
    # BeamNGpy expects quaternion ordering x/y/z/w.
    rotation = Rotation.from_matrix([
        matrix[0:3],
        matrix[3:6],
        matrix[6:9],
    ])

    ego = next(
        vehicle
        for vehicle in scenario['vehicles']
        if vehicle['name'] == 'ego'
    )

    ego['pos'] = position
    ego['rot'] = rotation.as_quat().tolist()

    return scenario


# ============================================================
# SCENARIO LAUNCHING
# ============================================================

def launch_scenario(context):

    launch_dir = Path(__file__).resolve().parent

    scenario_path = launch_dir / 'silesia_scenario.json'

    # Launch arguments
    spawn_name = LaunchConfiguration('spawn').perform(context)

    connection_parameters = {
        'host': LaunchConfiguration('host').perform(context),
        'port': int(LaunchConfiguration('port').perform(context)),
    }

    cleanup_handlers = []

    # --------------------------------------------------------
    # Optional spawn-point modification
    # --------------------------------------------------------

    if spawn_name:

        spawn_file = LaunchConfiguration(
            'spawn_file'
        ).perform(context)

        scenario = json.loads(
            scenario_path.read_text(encoding='utf-8')
        )

        scenario_at_spawn(
            scenario,
            spawn_file,
            spawn_name
        )

        # Create a temporary scenario file.
        # The original scenario JSON remains unchanged.
        temporary_dir = tempfile.TemporaryDirectory(
            prefix='adc27-spawn-'
        )

        scenario_path = (
            Path(temporary_dir.name) / 'silesia_scenario.json'
        )

        scenario_path.write_text(
            json.dumps(scenario, indent=4),
            encoding='utf-8'
        )

        # Remove the temporary directory when ROS shuts down.
        def cleanup(context):
            temporary_dir.cleanup()

        cleanup_handlers.append(
            RegisterEventHandler(
                OnShutdown(
                    on_shutdown=[
                        OpaqueFunction(function=cleanup)
                    ]
                )
            )
        )

    # ========================================================
    # BEAMNG ROS2 BRIDGE
    # ========================================================

    beamng_bridge = Node(
        name='beamng_bridge',
        package='beamng_ros2',
        executable='beamng_bridge',
        output='screen',
        emulate_tty=True,
        parameters=[
            connection_parameters,
            {'launch': False},
        ],
    )

    # ========================================================
    # START SCENARIO
    # ========================================================

    scenario_starter = ExecuteProcess(
        cmd=[
            'ros2',
            'service',
            'call',
            '/beamng_bridge/start_scenario',
            'beamng_msgs/srv/StartScenario',
            json.dumps({
                'path_to_scenario_definition': str(scenario_path)
            }),
        ],
        output='screen',
    )

    # ========================================================
    # BEAMNG AGENT
    # ========================================================

    beamng_agent = Node(
        name='beamng_agent',
        package='beamng_agent',
        executable='beamng_agent',
        output='screen',
        emulate_tty=True,
        parameters=[
            connection_parameters,
            {'driving_mode': 'keyboard'},
            {'vehicle_id': 'ego'},
            {'vehicle_type': 'sedan'},
        ],
    )

    # ========================================================
    # FAST IMU NODE
    # ========================================================

    imu_fast_node = Node(
        package='imu_fast',
        executable='imu_fast_node',
        name='imu_fast_node',
        output='screen',
        emulate_tty=True,
        parameters=[
            connection_parameters,
            {
                'vehicle_id': 'ego',

                # Sensor noise
                'gyro_noise_std': 0.005,
                'acc_noise_std': 0.05,

                # Constant gyroscope bias
                'gyro_bias_x': 0.01,
                'gyro_bias_y': -0.005,
                'gyro_bias_z': 0.008,

                # Use the sensor's own BeamNG measurement timestamp
                'use_sim_time': False,
            },
        ],
    )

    # ========================================================
    # START AGENT AFTER SCENARIO
    # ========================================================

    wait_for_setup = RegisterEventHandler(
        OnProcessExit(
            target_action=scenario_starter,
            on_exit=[
                beamng_agent,

                # Allow BeamNG to make the vehicle available
                # before imu_fast connects to it.
                TimerAction(
                    period=2.0,
                    actions=[imu_fast_node]
                ),
            ],
        )
    )

    return [
        *cleanup_handlers,
        wait_for_setup,
        beamng_bridge,
        scenario_starter,
    ]


# ============================================================
# LAUNCH DESCRIPTION
# ============================================================

def generate_launch_description():

    default_spawns = (
        Path(__file__).resolve().parent.parent
        / 'config'
        / 'silesia_spawn_points.jsonl'
    )

    return LaunchDescription([

        # ----------------------------------------------------
        # BeamNG connection parameters
        # ----------------------------------------------------

        DeclareLaunchArgument(
            'host',
            default_value='127.0.0.1',
            description=(
                'Address of the running BeamNG.tech instance. '
                'Use host.docker.internal for Windows Docker Desktop.'
            ),
        ),

        DeclareLaunchArgument(
            'port',
            default_value='25252',
            description='TechCom port of the running BeamNG.tech instance.',
        ),

        # ----------------------------------------------------
        # Optional spawn selection
        # ----------------------------------------------------

        DeclareLaunchArgument(
            'spawn',
            default_value='',
            description=(
                'SpawnSphere name. Leave empty to use '
                'the original scenario pose.'
            ),
        ),

        DeclareLaunchArgument(
            'spawn_file',
            default_value=str(default_spawns),
            description=(
                'Saved PlayerDropPoints/items.level.json '
                'file visible inside the container.'
            ),
        ),

        OpaqueFunction(function=launch_scenario),
    ])
