//
// Academic License - for use in teaching, academic research, and meeting
// course requirements at degree granting institutions only.  Not for
// government, commercial, or other organizational use.
//
// create_cam2body_transform.cpp
//
// Code generation for function 'create_cam2body_transform'
//

// Include files
#include "create_cam2body_transform.h"
#include <cstring>

// Function Definitions
void create_cam2body_transform(const float R_body_camera[9],
                               const float p_body_camera[3],
                               double T_body_camera[16])
{
  std::memset(&T_body_camera[0], 0, 16U * sizeof(double));
  for (int i{0}; i < 3; i++) {
    int T_body_camera_tmp;
    T_body_camera_tmp = i << 2;
    T_body_camera[T_body_camera_tmp] = R_body_camera[3 * i];
    T_body_camera[T_body_camera_tmp + 1] = R_body_camera[3 * i + 1];
    T_body_camera[T_body_camera_tmp + 2] = R_body_camera[3 * i + 2];
    T_body_camera[i + 12] = p_body_camera[i];
  }
  T_body_camera[15] = 1.0;
}

// End of code generation (create_cam2body_transform.cpp)
