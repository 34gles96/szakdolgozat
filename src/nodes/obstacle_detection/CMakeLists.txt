cmake_minimum_required(VERSION 3.8)
project(obstacle_detection)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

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
find_package(cv_bridge REQUIRED)

find_package(OpenCV REQUIRED)

find_package(cam_msg_interface REQUIRED)


# ==========================================
# Existing lane-processing directories
# ==========================================

set(LANE_NODE_DIR
    "/ADC_27/src/nodes/cam_node"
)


# ==========================================
# Executable
# ==========================================

add_executable(obstacle_detection_node

    # ROS 2 node
    src/obstacle_detection_node.cpp
    src/videoRecorder_Obstacle.cpp

    # Original obstacle & lane implementations from cam_node
    ${LANE_NODE_DIR}/src/obstacleDetect.cpp
    ${LANE_NODE_DIR}/src/fitLanePoly.cpp
    ${LANE_NODE_DIR}/src/roadLineValidator.cpp
    ${LANE_NODE_DIR}/src/horizontConfig.cpp
    ${LANE_NODE_DIR}/src/roadBoundary.cpp
)


# ==========================================
# Include directories
# ==========================================

target_include_directories(obstacle_detection_node PRIVATE

    ${OpenCV_INCLUDE_DIRS}

    ${CMAKE_CURRENT_SOURCE_DIR}/include
    ${CMAKE_CURRENT_SOURCE_DIR}/include/obstacle_detection

    ${LANE_NODE_DIR}/include/cam_node
)


# ==========================================
# ROS 2 dependencies
# ==========================================

ament_target_dependencies(obstacle_detection_node

    rclcpp
    sensor_msgs
    std_msgs
    cv_bridge
    cam_msg_interface
)


# ==========================================
# OpenCV, Yaml libraries
# ==========================================

target_link_libraries(obstacle_detection_node
    ${OpenCV_LIBS}
    yaml-cpp
)


# ==========================================
# Install executable & headers
# ==========================================

install(TARGETS obstacle_detection_node
    DESTINATION lib/${PROJECT_NAME}
)

install(DIRECTORY include/
    DESTINATION include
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