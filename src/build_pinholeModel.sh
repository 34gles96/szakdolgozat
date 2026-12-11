
#!/bin/bash

set -e

# =========================================================
# Workspace configuration
# =========================================================

# Directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Actual workspace root: /ADC_27
WORKSPACE_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

# Default: optimized build with debugging information.
# Override with BUILD_TYPE=Release or BUILD_TYPE=Debug.
BUILD_TYPE="${BUILD_TYPE:-RelWithDebInfo}"

echo "======================================"
echo " Building Camera Publisher"
echo " Workspace: $WORKSPACE_DIR"
echo " Build type: $BUILD_TYPE"
echo "======================================"

# =========================================================
# 1. Source ROS 2 Humble
# =========================================================

source /opt/ros/humble/setup.bash

# =========================================================
# 2. Build camera_publisher and its dependencies
# =========================================================

cd "$WORKSPACE_DIR"

colcon build \
    --symlink-install \
    --packages-up-to camera_publisher \
    --cmake-args \
    "-DCMAKE_BUILD_TYPE=$BUILD_TYPE"

echo ""
echo "Build finished successfully."

# =========================================================
# 3. Source workspace overlay
# =========================================================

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

echo ""
echo "======================================"
echo " Build completed successfully!"
echo " Build type: $BUILD_TYPE"
echo "======================================"
