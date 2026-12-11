//
// Academic License - for use in teaching, academic research, and meeting
// course requirements at degree granting institutions only.  Not for
// government, commercial, or other organizational use.
//
// perform_point_transform.cpp
//
// Code generation for function 'perform_point_transform'
//

// Include files
#include "perform_point_transform.h"

// Function Definitions
void perform_point_transform(const float T_ab[16], const float p_b[3],
                             float p_a[3])
{
  float b_T_ab[4];
  float p_b_idx_0;
  float p_b_idx_1;
  float p_b_idx_2;
  //  Generic homogeneous point transformation.
  //  T_ab : B -> A
  p_b_idx_0 = p_b[0];
  p_b_idx_1 = p_b[1];
  p_b_idx_2 = p_b[2];
  for (int i{0}; i < 4; i++) {
    b_T_ab[i] = ((T_ab[i] * p_b_idx_0 + T_ab[i + 4] * p_b_idx_1) +
                 T_ab[i + 8] * p_b_idx_2) +
                T_ab[i + 12];
  }
  p_a[0] = b_T_ab[0];
  p_a[1] = b_T_ab[1];
  p_a[2] = b_T_ab[2];
}

// End of code generation (perform_point_transform.cpp)
