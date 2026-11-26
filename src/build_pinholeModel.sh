
#!/bin/bash

set -e

# Directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Actual workspace root: /ADC_27
WORKSPACE_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

echo "======================================"
echo " Building Camera Publisher"
echo " Workspace: $WORKSPACE_DIR"
echo "======================================"

# ROS 2 base environment
source /opt/ros/humble/setup.bash

# Build from workspace root
cd "$WORKSPACE_DIR"

colcon build \
    --symlink-install \
    --packages-up-to camera_publisher

echo ""
echo "Build finished successfully."

# Source overlay inside this script
if [ -f "$WORKSPACE_DIR/install/setup.bash" ]; then

    source "$WORKSPACE_DIR/install/setup.bash"

    echo ""
    echo "======================================"
    echo " Camera Publisher environment is ready"
    echo "======================================"

    echo ""
    echo "Available executables:"
    ros2 pkg executables camera_publisher

    echo ""
    echo "To run the Camera Publisher:"
    echo "ros2 run camera_publisher camera_publisher_node"

    echo ""
    echo "To use the package in your CURRENT terminal, run:"
    echo "source /opt/ros/humble/setup.bash"
    echo "source $WORKSPACE_DIR/install/setup.bash"

else

    echo "[ERROR] $WORKSPACE_DIR/install/setup.bash not found."
    exit 1

fi
