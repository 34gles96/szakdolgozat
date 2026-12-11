//
// Academic License - for use in teaching, academic research, and meeting
// course requirements at degree granting institutions only.  Not for
// government, commercial, or other organizational use.
//
// perform_ECEF2ENU.h
//
// Code generation for function 'perform_ECEF2ENU'
//

#ifndef PERFORM_ECEF2ENU_H
#define PERFORM_ECEF2ENU_H

// Include files
#include "rtwtypes.h"
#include <cstddef>
#include <cstdlib>

// Function Declarations
extern void perform_ECEF2ENU(const double p_ecef[3],
                             const double T_enu_ecef[16], double p_enu[3]);

#endif
// End of code generation (perform_ECEF2ENU.h)
