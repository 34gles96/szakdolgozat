//
// Academic License - for use in teaching, academic research, and meeting
// course requirements at degree granting institutions only.  Not for
// government, commercial, or other organizational use.
//
// initialize_ENU_origin.cpp
//
// Code generation for function 'initialize_ENU_origin'
//

// Include files
#include "initialize_ENU_origin.h"
#include <cmath>
#include <cstring>

// Function Definitions
void initialize_ENU_origin(const double lla0[3], double p_ecef0[3],
                           double T_enu_ecef[16])
{
  double R_enu_ecef[9];
  double N;
  double X_0_tmp;
  double Y_0_tmp;
  double a_tmp;
  double b_X_0_tmp;
  double p_ecef0_tmp;
  // constant values during trasnfromation from LLA 2 Ecef
  // Earth fattening
  a_tmp = std::sin(lla0[0]);
  N = 6.378137E+6 / std::sqrt(1.0 - 0.0066943799901413165 * (a_tmp * a_tmp));
  //  prime vecrtical radius
  // trasnfromation the inital positiom from LLA to Ecef (WGS84 equations)
  X_0_tmp = std::cos(lla0[0]);
  b_X_0_tmp = std::cos(lla0[1]);
  Y_0_tmp = std::sin(lla0[1]);
  // creating inital pos in ECEF that is origin of ENU frame
  p_ecef0_tmp = (N + lla0[2]) * X_0_tmp;
  p_ecef0[0] = p_ecef0_tmp * b_X_0_tmp;
  p_ecef0[1] = p_ecef0_tmp * Y_0_tmp;
  p_ecef0[2] = (N * 0.99330562000985867 + lla0[2]) * a_tmp;
  // construction the rotation transfromation from ecef to ENU
  R_enu_ecef[0] = -Y_0_tmp;
  R_enu_ecef[3] = b_X_0_tmp;
  R_enu_ecef[6] = 0.0;
  R_enu_ecef[1] = -a_tmp * b_X_0_tmp;
  R_enu_ecef[4] = -a_tmp * Y_0_tmp;
  R_enu_ecef[7] = X_0_tmp;
  R_enu_ecef[2] = X_0_tmp * b_X_0_tmp;
  R_enu_ecef[5] = X_0_tmp * Y_0_tmp;
  R_enu_ecef[8] = a_tmp;
  // hom transfromation is described by : p_enu = R*p_ecef - R*p_ecef0
  // homogenius translation
  // connstruction the fix homogenus transfromation matix: 'rotation +
  // translation'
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
  a_tmp = p_ecef0[0];
  N = p_ecef0[1];
  X_0_tmp = p_ecef0[2];
  for (int i{0}; i < 3; i++) {
    T_enu_ecef[i + 12] = (R_enu_ecef[i] * a_tmp + R_enu_ecef[i + 3] * N) +
                         R_enu_ecef[i + 6] * X_0_tmp;
  }
  T_enu_ecef[15] = 1.0;
}

// End of code generation (initialize_ENU_origin.cpp)
