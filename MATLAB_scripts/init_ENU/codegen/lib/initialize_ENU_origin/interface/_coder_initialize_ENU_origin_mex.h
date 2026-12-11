//
// Academic License - for use in teaching, academic research, and meeting
// course requirements at degree granting institutions only.  Not for
// government, commercial, or other organizational use.
//
// _coder_initialize_ENU_origin_mex.h
//
// Code generation for function 'initialize_ENU_origin'
//

#ifndef _CODER_INITIALIZE_ENU_ORIGIN_MEX_H
#define _CODER_INITIALIZE_ENU_ORIGIN_MEX_H

// Include files
#include "emlrt.h"
#include "mex.h"
#include "tmwtypes.h"

// Function Declarations
MEXFUNCTION_LINKAGE void mexFunction(int32_T nlhs, mxArray *plhs[],
                                     int32_T nrhs, const mxArray *prhs[]);

emlrtCTX mexFunctionCreateRootTLS();

void unsafe_initialize_ENU_origin_mexFunction(int32_T nlhs, mxArray *plhs[2],
                                              int32_T nrhs,
                                              const mxArray *prhs[1]);

#endif
// End of code generation (_coder_initialize_ENU_origin_mex.h)
