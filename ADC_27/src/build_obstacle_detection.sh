
#!/bin/bash

set -e

# =========================================================
# Workspace configuration
# =========================================================

WORKSPACE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Default: optimized build with debugging information.
# Override with BUILD_TYPE=Release or BUILD_TYPE=Debug.
BUILD_TYPE="${BUILD_TYPE:-RelWithDebInfo}"

echo "======================================"
echo " Building Obstacle Detection"
echo " Workspace: $WORKSPACE_DIR"
echo " Build type: $BUILD_TYPE"
echo "======================================"

# =========================================================
# 1. Source ROS 2 Humble
# =========================================================

source /opt/ros/humble/setup.bash

# =========================================================
# 2. Build obstacle_detection
# =========================================================

cd "$WORKSPACE_DIR"

colcon build \
    --symlink-install \
    --packages-select obstacle_detection \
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
    echo " Obstacle Detection environment ready"
    echo "======================================"

    echo ""
    echo "Available executables:"
    ros2 pkg executables obstacle_detection

    echo ""
    echo "To source the environment in your CURRENT terminal:"
    echo "source /opt/ros/humble/setup.bash"
    echo "source $WORKSPACE_DIR/install/setup.bash"

else
    echo "[ERROR] install/setup.bash not found."
    exit 1
fi

echo ""
echo "Build completed successfully!"
echo "Build type: $BUILD_TYPE"
