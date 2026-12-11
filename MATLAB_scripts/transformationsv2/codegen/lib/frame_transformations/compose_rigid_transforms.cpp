//
// Academic License - for use in teaching, academic research, and meeting
// course requirements at degree granting institutions only.  Not for
// government, commercial, or other organizational use.
//
// compose_rigid_transforms.cpp
//
// Code generation for function 'compose_rigid_transforms'
//

// Include files
#include "compose_rigid_transforms.h"

// Function Definitions
void compose_rigid_transforms(const float T_ab[16], const float T_bc[16],
                              float T_ac[16])
{
  //  T_ab : B -> A
  //  T_bc : C -> B
  //  T_ac : C -> A
  for (int i{0}; i < 4; i++) {
    float f;
    float f1;
    float f2;
    float f3;
    f = T_ab[i];
    f1 = T_ab[i + 4];
    f2 = T_ab[i + 8];
    f3 = T_ab[i + 12];
    for (int i1{0}; i1 < 4; i1++) {
      int i2;
      i2 = i1 << 2;
      T_ac[i + i2] = ((f * T_bc[i2] + f1 * T_bc[i2 + 1]) + f2 * T_bc[i2 + 2]) +
                     f3 * T_bc[i2 + 3];
    }
  }
}

// End of code generation (compose_rigid_transforms.cpp)
