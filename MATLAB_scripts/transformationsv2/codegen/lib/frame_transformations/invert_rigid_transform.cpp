//
// Academic License - for use in teaching, academic research, and meeting
// course requirements at degree granting institutions only.  Not for
// government, commercial, or other organizational use.
//
// invert_rigid_transform.cpp
//
// Code generation for function 'invert_rigid_transform'
//

// Include files
#include "invert_rigid_transform.h"
#include <cstring>

// Function Definitions
void invert_rigid_transform(const float T_ab[16], double T_ba[16])
{
  float R_ba[9];
  float f;
  float f1;
  float f2;
  //  T_ab : B -> A
  //  T_ba : A -> B
  for (int i{0}; i < 3; i++) {
    R_ba[3 * i] = T_ab[i];
    R_ba[3 * i + 1] = T_ab[i + 4];
    R_ba[3 * i + 2] = T_ab[i + 8];
  }
  std::memset(&T_ba[0], 0, 16U * sizeof(double));
  for (int i{0}; i < 3; i++) {
    int T_ba_tmp;
    T_ba_tmp = i << 2;
    T_ba[T_ba_tmp] = R_ba[3 * i];
    T_ba[T_ba_tmp + 1] = R_ba[3 * i + 1];
    T_ba[T_ba_tmp + 2] = R_ba[3 * i + 2];
  }
  for (int i{0}; i < 9; i++) {
    R_ba[i] = -R_ba[i];
  }
  f = T_ab[12];
  f1 = T_ab[13];
  f2 = T_ab[14];
  for (int i{0}; i < 3; i++) {
    T_ba[i + 12] = (R_ba[i] * f + R_ba[i + 3] * f1) + R_ba[i + 6] * f2;
  }
  T_ba[15] = 1.0;
}

// End of code generation (invert_rigid_transform.cpp)
