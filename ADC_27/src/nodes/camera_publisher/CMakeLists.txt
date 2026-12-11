
cmake_minimum_required(VERSION 3.8)
project(camera_publisher)

if(CMAKE_COMPILER_IS_GNUCXX OR CMAKE_CXX_COMPILER_ID MATCHES "Clang")
  add_compile_options(-Wall -Wextra -Wpedantic)
endif()

# ==========================================
# Dependencies
# ==========================================

find_package(ament_cmake REQUIRED)
find_package(yaml-cpp REQUIRED)
find_package(rclcpp REQUIRED)
find_package(sensor_msgs REQUIRED)
find_package(std_msgs REQUIRED)
find_package(message_filters REQUIRED)
find_package(cv_bridge REQUIRED)

find_package(OpenCV REQUIRED)

find_package(cam_msg_interface REQUIRED)


# ==========================================
# Existing camera-processing directories
# ==========================================

set(CAM_NODE_DIR
    "/ADC_27/src/nodes/cam_node"
)


# ==========================================
# Executable
# ==========================================

add_executable(camera_publisher_node

    # New ROS 2 node
        src/CamTransmitter.cpp

    # Reuse existing camera-processing implementations
    ${CAM_NODE_DIR}/src/readConfig.cpp
    ${CAM_NODE_DIR}/src/pinholeBackProjection.cpp
)


# ==========================================
# Include directories
# ==========================================

target_include_directories(camera_publisher_node PRIVATE

    ${OpenCV_INCLUDE_DIRS}

    ${CAM_NODE_DIR}/include/cam_node
)


# ==========================================
# ROS 2 dependencies
# ==========================================

ament_target_dependencies(camera_publisher_node

    rclcpp
    sensor_msgs
    std_msgs
    message_filters
    cv_bridge
    cam_msg_interface
)


# ==========================================
# OpenCV, Yaml libraries
# ==========================================

target_link_libraries(camera_publisher_node
    ${OpenCV_LIBS}
    yaml-cpp
)


# ==========================================
# Install executable
# ==========================================

install(TARGETS camera_publisher_node
    DESTINATION lib/${PROJECT_NAME}
)


# ==========================================
# Testing
# ==========================================

if(BUILD_TESTING)
  find_package(ament_lint_auto REQUIRED)

  set(ament_cmake_copyright_FOUND TRUE)
  set(ament_cmake_cpplint_FOUND TRUE)

  ament_lint_auto_find_test_dependencies()
endif()

ament_package()
