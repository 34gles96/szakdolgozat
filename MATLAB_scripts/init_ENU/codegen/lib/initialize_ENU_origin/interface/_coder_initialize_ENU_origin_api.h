//
// Academic License - for use in teaching, academic research, and meeting
// course requirements at degree granting institutions only.  Not for
// government, commercial, or other organizational use.
//
// _coder_initialize_ENU_origin_api.h
//
// Code generation for function 'initialize_ENU_origin'
//

#ifndef _CODER_INITIALIZE_ENU_ORIGIN_API_H
#define _CODER_INITIALIZE_ENU_ORIGIN_API_H

// Include files
#include "emlrt.h"
#include "mex.h"
#include "tmwtypes.h"
#include <algorithm>
#include <cstring>

// Variable Declarations
extern emlrtCTX emlrtRootTLSGlobal;
extern emlrtContext emlrtContextGlobal;

// Function Declarations
void initialize_ENU_origin(real_T lla0[3], real_T p_ecef0[3],
                           real_T T_enu_ecef[16]);

void initialize_ENU_origin_api(const mxArray *prhs, int32_T nlhs,
                               const mxArray *plhs[2]);

void initialize_ENU_origin_atexit();

void initialize_ENU_origin_initialize();

void initialize_ENU_origin_terminate();

void initialize_ENU_origin_xil_shutdown();

void initialize_ENU_origin_xil_terminate();

#endif
// End of code generation (_coder_initialize_ENU_origin_api.h)
