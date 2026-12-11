//
// Academic License - for use in teaching, academic research, and meeting
// course requirements at degree granting institutions only.  Not for
// government, commercial, or other organizational use.
//
// create_ECEF2ENU_transform.cpp
//
// Code generation for function 'create_ECEF2ENU_transform'
//

// Include files
#include "create_ECEF2ENU_transform.h"
#include "perform_LLA2ECEF.h"
#include <cmath>
#include <cstring>

// Function Definitions
void create_ECEF2ENU_transform(const double refLla[3], double T_enu_ecef[16])
{
  double R_enu_ecef[9];
  double p_ecef0[3];
  double cosLam;
  double cosPhi;
  double sinLam;
  double sinPhi;
  //  Creates the constant ECEF -> ENU homogeneous transformation.
  sinPhi = std::sin(refLla[0]);
  cosPhi = std::cos(refLla[0]);
  sinLam = std::sin(refLla[1]);
  cosLam = std::cos(refLla[1]);
  R_enu_ecef[0] = -sinLam;
  R_enu_ecef[3] = cosLam;
  R_enu_ecef[6] = 0.0;
  R_enu_ecef[1] = -sinPhi * cosLam;
  R_enu_ecef[4] = -sinPhi * sinLam;
  R_enu_ecef[7] = cosPhi;
  R_enu_ecef[2] = cosPhi * cosLam;
  R_enu_ecef[5] = cosPhi * sinLam;
  R_enu_ecef[8] = sinPhi;
  perform_LLA2ECEF(refLla, p_ecef0);
  std::memset(&T_enu_ecef[0], 0, 16U * sizeof(double));
  for (int i{0}; i < 3; i++) {
    int T_enu_ecef_tmp;
    T_enu_ecef_tmp = i << 2;
    T_enu_ecef[T_enu_ecef_tmp] = R_enu_ecef[3 * i];
    T_enu_ecef[T_enu_ecef_tmp + 1] = R_enu_ecef[3 * i + 1];
    T_enu_ecef[T_enu_ecef_tmp + 2] = R_enu_ecef[3 * i + 2];
  }
  for (int i{0}; i < 9; i++) {
    R_enu_ecef[i] = -R_enu_ecef[i];
  }
  sinPhi = p_ecef0[0];
  cosPhi = p_ecef0[1];
  sinLam = p_ecef0[2];
  for (int i{0}; i < 3; i++) {
    T_enu_ecef[i + 12] = (R_enu_ecef[i] * sinPhi + R_enu_ecef[i + 3] * cosPhi) +
                         R_enu_ecef[i + 6] * sinLam;
  }
  T_enu_ecef[15] = 1.0;
}

// End of code generation (create_ECEF2ENU_transform.cpp)
