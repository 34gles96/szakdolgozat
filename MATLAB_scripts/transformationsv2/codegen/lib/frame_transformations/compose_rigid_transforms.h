//
// Academic License - for use in teaching, academic research, and meeting
// course requirements at degree granting institutions only.  Not for
// government, commercial, or other organizational use.
//
// compose_rigid_transforms.h
//
// Code generation for function 'compose_rigid_transforms'
//

#ifndef COMPOSE_RIGID_TRANSFORMS_H
#define COMPOSE_RIGID_TRANSFORMS_H

// Include files
#include "rtwtypes.h"
#include <cstddef>
#include <cstdlib>

// Function Declarations
extern void compose_rigid_transforms(const float T_ab[16], const float T_bc[16],
                                     float T_ac[16]);

#endif
// End of code generation (compose_rigid_transforms.h)
