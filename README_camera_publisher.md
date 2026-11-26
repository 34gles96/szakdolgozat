
# Camera Publisher (ROS 2 Humble)

This package provides a ROS 2 C++ node that synchronizes stereo camera images, reconstructs a 3D point cloud, and publishes pixel-to-3D correspondences using the custom `Pixel3DArray` message.

## 1. What the node does

The `camera_publisher_node` performs the following operations:

1. Subscribes to the left and right camera image topics.
2. Synchronizes the two image streams using `message_filters` and approximate-time synchronization.
3. Converts the ROS images to OpenCV images using `cv_bridge`.
4. Computes stereo disparity using OpenCV `StereoSGBM`.
5. Calls the existing `pinHole2XYZ()` function to reconstruct a `CV_32FC3` XYZ matrix.
6. Iterates over the entire XYZ matrix (no ROI restriction and no white-pixel extraction).
7. Publishes every pixel with a valid 3D measurement as a `Pixel3D` element in a `Pixel3DArray` message.

Measurements with non-finite coordinates or non-positive Z are omitted. The message header is copied from the left camera image, so the original camera timestamp and frame ID are preserved.

## 2. ROS topics and message format

### Subscribed camera topics

The current implementation subscribes to these topics:

```text
/vehicles/beamng_bridge/sensors/camera_L/colour
/vehicles/beamng_bridge/sensors/camera_R/colour
```

For a different simulator or a physical stereo camera, change these topic names in `src/CamTransmitter.cpp` to match the image topics published by the camera driver.

The two images are approximately synchronized with a maximum interval of 20 ms.

### Published topic

```text
/pixel_3d
```

Message type:

```text
cam_msg_interface/msg/Pixel3DArray
```

The message contains a header and an array of correspondences. Each correspondence contains:

```text
int32   u
int32   v
float32 x
float32 y
float32 z
```

Here, `(u, v)` is the pixel coordinate in the original left image, and `(x, y, z)` is the reconstructed 3D point in the camera coordinate frame. This is a camera-frame point cloud; it is not transformed to ENU.

Only valid reconstructed points are included, so the number of correspondences may be smaller than `image_width * image_height`.

## 3. Prerequisites and dependencies

The machine must have **ROS 2 Humble** and a working ROS 2 workspace installed. The package also uses the following dependencies:

- ROS 2: `rclcpp`, `sensor_msgs`, `std_msgs`, `message_filters`, and `cv_bridge`.
- Custom interface package: `cam_msg_interface` (included in this workspace).
- OpenCV: stereo matching and image/matrix processing.
- yaml-cpp: reading the camera calibration YAML file.
- The existing camera-processing code: `readConfig.cpp/.hpp` and `pinholeBackProjection.cpp/.hpp`, reused from the `cam_node` source tree.

On Ubuntu with ROS 2 Humble, the system dependencies can be installed with:

```bash
sudo apt update
sudo apt install \
    ros-humble-rclcpp \
    ros-humble-sensor-msgs \
    ros-humble-std-msgs \
    ros-humble-message-filters \
    ros-humble-cv-bridge \
    libopencv-dev \
    libyaml-cpp-dev
```

The ROS 2 installation should also provide the usual build tools, including `colcon` and `ament_cmake`. If they are not installed, install the appropriate ROS 2 Humble development tools for your environment.

## 4. Camera calibration and reused source files

The node loads the camera parameters from:

```text
/home/base/ADC_27/configData/cam_config/CameraConfig.yaml
```

Update this path in `src/CamTransmitter.cpp` if the workspace or configuration file is located elsewhere. The YAML file must contain calibration data compatible with the stereo camera pair.

The current CMake configuration reuses these files from the existing `cam_node` package:

```text
/ADC_27/src/nodes/cam_node/include/cam_node/readConfig.hpp
/ADC_27/src/nodes/cam_node/include/cam_node/pinholeBackProjection.hpp
/ADC_27/src/nodes/cam_node/src/readConfig.cpp
/ADC_27/src/nodes/cam_node/src/pinholeBackProjection.cpp
```

The `camera_publisher` target compiles the two implementation files directly. It does **not** need to build or run the original `cam_node` executable. If the workspace is moved or these files are relocated, update the corresponding paths in `nodes/camera_publisher/CMakeLists.txt`.

## 5. Build using the provided script

The build script is located at:

```text
/ADC_27/src/build_pinholeModel.sh
```

Run it with:

```bash
/ADC_27/src/build_pinholeModel.sh
```

The script identifies `/ADC_27` as the workspace root and runs a build equivalent to:

```bash
colcon build --symlink-install --packages-up-to camera_publisher
```

This builds `camera_publisher` and its package dependencies, including `cam_msg_interface`. It does not build the original `cam_node` package as a ROS executable.

**After the script finishes, follow the environment setup instructions printed at the end of its output.** In a terminal where you want to run or inspect the node, source the ROS and workspace environments. For this workspace, the commands are:

```bash
source /opt/ros/humble/setup.bash
source /ADC_27/install/setup.bash
```

If you open another terminal, source both setup files in that terminal too.

## 6. Run the camera publisher

Start the simulator or camera driver so that both left and right image topics are being published. Then, in a terminal with the workspace sourced, run:

```bash
ros2 run camera_publisher camera_publisher_node
```

The node currently enables simulation time (`use_sim_time=true`). For simulation-time timestamps to advance, the simulator must publish `/clock`. If using a physical camera with system time, change the `use_sim_time` override in the node constructor to `false` or remove it.

Useful checks from another sourced terminal:

```bash
ros2 topic list
ros2 topic info /pixel_3d
ros2 topic echo /pixel_3d
```

`ros2 topic echo` can print a very large message because the node publishes many correspondences per frame. Use it cautiously; `ros2 topic info /pixel_3d` is a lighter way to verify that the publisher exists.

## 7. Subscribe from Python

A Python ROS 2 node can subscribe directly to the custom message. The `cam_msg_interface` package must be built and the workspace overlay must be sourced in the Python node's terminal.

Minimal example:

```python
import rclpy
from rclpy.node import Node

from cam_msg_interface.msg import Pixel3DArray


class Pixel3DSubscriber(Node):
    def __init__(self):
        super().__init__('pixel3d_subscriber')

        self.subscription = self.create_subscription(
            Pixel3DArray,
            '/pixel_3d',
            self.camera_callback,
            1
        )

        self.get_logger().info('Subscribed to /pixel_3d')

    def camera_callback(self, msg: Pixel3DArray):
        self.get_logger().info(
            f'Received {len(msg.correspondences)} 3D correspondences '
            f'at time {msg.header.stamp.sec}.{msg.header.stamp.nanosec:09d}'
        )

        # Each element contains pixel coordinates (u, v)
        # and the corresponding camera-frame 3D coordinates (x, y, z).
        for point in msg.correspondences:
            u = point.u
            v = point.v
            x = point.x
            y = point.y
            z = point.z

            # Use the correspondence here.
            # Avoid logging every point at camera frame rate.


def main(args=None):
    rclpy.init(args=args)
    node = Pixel3DSubscriber()

    try:
        rclpy.spin(node)
    except KeyboardInterrupt:
        pass
    finally:
        node.destroy_node()
        rclpy.shutdown()


if __name__ == '__main__':
    main()
```

If the subscriber is in a separate ROS 2 Python package, declare `rclpy` and `cam_msg_interface` as dependencies in that package's `package.xml`.

## 8. Important notes

- The output coordinates are in the **camera frame**, as returned by `pinHole2XYZ()`; no camera-to-body or camera-to-ENU transformation is performed here.
- The `(u, v)` coordinates refer to pixels in the original left image.
- The node processes the full image, without an ROI or white-lane-pixel filter.
- Invalid 3D measurements are skipped.
- Dense point mappings can produce large messages and significant serialization/network load, especially at high image resolutions and frame rates.
- The current topic names, calibration-file path, and reused `cam_node` source paths are project-specific and may need to be adjusted for another machine or camera setup.
