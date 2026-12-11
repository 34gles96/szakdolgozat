//
// Academic License - for use in teaching, academic research, and meeting
// course requirements at degree granting institutions only.  Not for
// government, commercial, or other organizational use.
//
// perform_LLA2ECEF.cpp
//
// Code generation for function 'perform_LLA2ECEF'
//

// Include files
#include "perform_LLA2ECEF.h"
#include <cmath>

// Function Definitions
void perform_LLA2ECEF(const double lla[3], double p_ecef[3])
{
  double N;
  double p_ecef_tmp;
  double sinPhi;
  //  lla = [latitude; longitude; altitude]
  //  latitude/longitude [rad], altitude [m]
  sinPhi = std::sin(lla[0]);
  N = 6.378137E+6 / std::sqrt(1.0 - 0.0066943799901413165 * sinPhi * sinPhi);
  p_ecef_tmp = (N + lla[2]) * std::cos(lla[0]);
  p_ecef[0] = p_ecef_tmp * std::cos(lla[1]);
  p_ecef[1] = p_ecef_tmp * std::sin(lla[1]);
  p_ecef[2] = (N * 0.99330562000985867 + lla[2]) * sinPhi;
}

// End of code generation (perform_LLA2ECEF.cpp)
