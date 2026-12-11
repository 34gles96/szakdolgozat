//
// Academic License - for use in teaching, academic research, and meeting
// course requirements at degree granting institutions only.  Not for
// government, commercial, or other organizational use.
//
// perform_body2ENU.cpp
//
// Code generation for function 'perform_body2ENU'
//

// Include files
#include "perform_body2ENU.h"

// Function Definitions
void perform_body2ENU(const float p_body[3], const float T_enu_body[16],
                      float p_enu[3])
{
  float b_T_enu_body[4];
  float p_body_idx_0;
  float p_body_idx_1;
  float p_body_idx_2;
  p_body_idx_0 = p_body[0];
  p_body_idx_1 = p_body[1];
  p_body_idx_2 = p_body[2];
  for (int i{0}; i < 4; i++) {
    b_T_enu_body[i] =
        ((T_enu_body[i] * p_body_idx_0 + T_enu_body[i + 4] * p_body_idx_1) +
         T_enu_body[i + 8] * p_body_idx_2) +
        T_enu_body[i + 12];
  }
  p_enu[0] = b_T_enu_body[0];
  p_enu[1] = b_T_enu_body[1];
  p_enu[2] = b_T_enu_body[2];
}

// End of code generation (perform_body2ENU.cpp)
