//
// Academic License - for use in teaching, academic research, and meeting
// course requirements at degree granting institutions only.  Not for
// government, commercial, or other organizational use.
//
// perform_cam2body.cpp
//
// Code generation for function 'perform_cam2body'
//

// Include files
#include "perform_cam2body.h"

// Function Definitions
void perform_cam2body(const float p_camera[3], const float T_body_camera[16],
                      float p_body[3])
{
  float b_T_body_camera[4];
  float p_camera_idx_0;
  float p_camera_idx_1;
  float p_camera_idx_2;
  p_camera_idx_0 = p_camera[0];
  p_camera_idx_1 = p_camera[1];
  p_camera_idx_2 = p_camera[2];
  for (int i{0}; i < 4; i++) {
    b_T_body_camera[i] = ((T_body_camera[i] * p_camera_idx_0 +
                           T_body_camera[i + 4] * p_camera_idx_1) +
                          T_body_camera[i + 8] * p_camera_idx_2) +
                         T_body_camera[i + 12];
  }
  p_body[0] = b_T_body_camera[0];
  p_body[1] = b_T_body_camera[1];
  p_body[2] = b_T_body_camera[2];
}

// End of code generation (perform_cam2body.cpp)
