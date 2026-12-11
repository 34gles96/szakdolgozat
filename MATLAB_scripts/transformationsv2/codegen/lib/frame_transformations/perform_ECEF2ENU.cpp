//
// Academic License - for use in teaching, academic research, and meeting
// course requirements at degree granting institutions only.  Not for
// government, commercial, or other organizational use.
//
// perform_ECEF2ENU.cpp
//
// Code generation for function 'perform_ECEF2ENU'
//

// Include files
#include "perform_ECEF2ENU.h"

// Function Definitions
void perform_ECEF2ENU(const double p_ecef[3], const double T_enu_ecef[16],
                      double p_enu[3])
{
  double b_T_enu_ecef[4];
  double p_ecef_idx_0;
  double p_ecef_idx_1;
  double p_ecef_idx_2;
  p_ecef_idx_0 = p_ecef[0];
  p_ecef_idx_1 = p_ecef[1];
  p_ecef_idx_2 = p_ecef[2];
  for (int i{0}; i < 4; i++) {
    b_T_enu_ecef[i] =
        ((T_enu_ecef[i] * p_ecef_idx_0 + T_enu_ecef[i + 4] * p_ecef_idx_1) +
         T_enu_ecef[i + 8] * p_ecef_idx_2) +
        T_enu_ecef[i + 12];
  }
  p_enu[0] = b_T_enu_ecef[0];
  p_enu[1] = b_T_enu_ecef[1];
  p_enu[2] = b_T_enu_ecef[2];
}

// End of code generation (perform_ECEF2ENU.cpp)
