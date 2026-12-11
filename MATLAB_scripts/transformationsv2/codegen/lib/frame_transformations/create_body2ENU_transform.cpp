//
// Academic License - for use in teaching, academic research, and meeting
// course requirements at degree granting institutions only.  Not for
// government, commercial, or other organizational use.
//
// create_body2ENU_transform.cpp
//
// Code generation for function 'create_body2ENU_transform'
//

// Include files
#include "create_body2ENU_transform.h"
#include <cstring>

// Function Definitions
void create_body2ENU_transform(const float R_enu_body[9],
                               const float p_enu_body[3], double T_enu_body[16])
{
  //  This transform generally changes with time.
  std::memset(&T_enu_body[0], 0, 16U * sizeof(double));
  for (int i{0}; i < 3; i++) {
    int T_enu_body_tmp;
    T_enu_body_tmp = i << 2;
    T_enu_body[T_enu_body_tmp] = R_enu_body[3 * i];
    T_enu_body[T_enu_body_tmp + 1] = R_enu_body[3 * i + 1];
    T_enu_body[T_enu_body_tmp + 2] = R_enu_body[3 * i + 2];
    T_enu_body[i + 12] = p_enu_body[i];
  }
  T_enu_body[15] = 1.0;
}

// End of code generation (create_body2ENU_transform.cpp)
