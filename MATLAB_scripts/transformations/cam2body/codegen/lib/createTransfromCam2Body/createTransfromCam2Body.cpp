//
// Academic License - for use in teaching, academic research, and meeting
// course requirements at degree granting institutions only.  Not for
// government, commercial, or other organizational use.
//
// createTransfromCam2Body.cpp
//
// Code generation for function 'createTransfromCam2Body'
//

// Include files
#include "createTransfromCam2Body.h"
#include <cstring>

// Function Definitions
void createTransfromCam2Body(const float x_c_in_b[3], const float y_c_in_b[3],
                             const float z_c_in_b[3],
                             const float origin_c_in_b[3], float T_b_c[16])
{
  float R_b_c[9];
  //
  //  Inputs:       cam frame expressed in body frame: orientation, tranlation
  //    x_c_in_b       type: single 3x1
  //    y_c_in_b       type: single 3x1
  //    z_c_in_b       type: single 3x1
  //    origin_c_in_b  type: single 3x1
  //
  //  Output:       Homogeneous transformation matrix
  //    T_b_c          single 4x4
  //  Rotation matrix: camera axes expressed in body frame
  R_b_c[0] = x_c_in_b[0];
  R_b_c[3] = y_c_in_b[0];
  R_b_c[6] = z_c_in_b[0];
  R_b_c[1] = x_c_in_b[1];
  R_b_c[4] = y_c_in_b[1];
  R_b_c[7] = z_c_in_b[1];
  R_b_c[2] = x_c_in_b[2];
  R_b_c[5] = y_c_in_b[2];
  R_b_c[8] = z_c_in_b[2];
  //  Homogeneous transformation matrix
  std::memset(&T_b_c[0], 0, 16U * sizeof(float));
  for (int i{0}; i < 3; i++) {
    int T_b_c_tmp;
    T_b_c_tmp = i << 2;
    T_b_c[T_b_c_tmp] = R_b_c[3 * i];
    T_b_c[T_b_c_tmp + 1] = R_b_c[3 * i + 1];
    T_b_c[T_b_c_tmp + 2] = R_b_c[3 * i + 2];
    T_b_c[i + 12] = origin_c_in_b[i];
  }
  T_b_c[15] = 1.0F;
}

// End of code generation (createTransfromCam2Body.cpp)
