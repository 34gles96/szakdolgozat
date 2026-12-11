# ADC_27
-Software implementation in ROS2 architecture
- Project needed to run in Linux container , its configuration described by compose-yaml file (TODO:uplode). Used livery desrcibed by CMakeLists.txt
-Includes: stereo cameras sync subscriber and callback func: (u,v) pixel mapping into (X,Y,Z) cam frame coordinate, naiv desired trajectory planning

# EKF
-Extended Kalman-filter design/implementation in MATLAB containing a c++ static lib generator script.
-Includes: transformation into shared frame, prediction(IMU, steering angle, velocity), correction(GNSS baseline, GNSS position), EKF needed to triggered by datas of prediction
or correction. In this way the states are always observable.
-States: position in ENU (3x1), orientation  described by quaternions(4x1): body2ENU, IMU bias in body-frame (3x1)
-Returned value :EKF-states 

# Transformation v2
-ALL possible transformation in homogenous form and C++ static lib. generator
