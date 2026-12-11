//
// Academic License - for use in teaching, academic research, and meeting
// course requirements at degree granting institutions only.  Not for
// government, commercial, or other organizational use.
//
// _coder_createTransfromCam2Body_api.h
//
// Code generation for function 'createTransfromCam2Body'
//

#ifndef _CODER_CREATETRANSFROMCAM2BODY_API_H
#define _CODER_CREATETRANSFROMCAM2BODY_API_H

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
void createTransfromCam2Body(real32_T x_c_in_b[3], real32_T y_c_in_b[3],
                             real32_T z_c_in_b[3], real32_T origin_c_in_b[3],
                             real32_T T_b_c[16]);

void createTransfromCam2Body_api(const mxArray *const prhs[4],
                                 const mxArray **plhs);

void createTransfromCam2Body_atexit();

void createTransfromCam2Body_initialize();

void createTransfromCam2Body_terminate();

void createTransfromCam2Body_xil_shutdown();

void createTransfromCam2Body_xil_terminate();

#endif
// End of code generation (_coder_createTransfromCam2Body_api.h)
