//
// Academic License - for use in teaching, academic research, and meeting
// course requirements at degree granting institutions only.  Not for
// government, commercial, or other organizational use.
//
// _coder_frame_transformations_api.h
//
// Code generation for function 'perform_LLA2ECEF'
//

#ifndef _CODER_FRAME_TRANSFORMATIONS_API_H
#define _CODER_FRAME_TRANSFORMATIONS_API_H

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
void compose_rigid_transforms(real32_T T_ab[16], real32_T T_bc[16],
                              real32_T T_ac[16]);

void compose_rigid_transforms_api(const mxArray *const prhs[2],
                                  const mxArray **plhs);

void create_ECEF2ENU_transform(real_T refLla[3], real_T T_enu_ecef[16]);

void create_ECEF2ENU_transform_api(const mxArray *prhs, const mxArray **plhs);

void create_body2ENU_transform(real32_T R_enu_body[9], real32_T p_enu_body[3],
                               real_T T_enu_body[16]);

void create_body2ENU_transform_api(const mxArray *const prhs[2],
                                   const mxArray **plhs);

void create_cam2body_transform(real32_T R_body_camera[9],
                               real32_T p_body_camera[3],
                               real_T T_body_camera[16]);

void create_cam2body_transform_api(const mxArray *const prhs[2],
                                   const mxArray **plhs);

void frame_transformations_atexit();

void frame_transformations_initialize();

void frame_transformations_terminate();

void frame_transformations_xil_shutdown();

void frame_transformations_xil_terminate();

void invert_rigid_transform(real32_T T_ab[16], real_T T_ba[16]);

void invert_rigid_transform_api(const mxArray *prhs, const mxArray **plhs);

void perform_ECEF2ENU(real_T p_ecef[3], real_T T_enu_ecef[16], real_T p_enu[3]);

void perform_ECEF2ENU_api(const mxArray *const prhs[2], const mxArray **plhs);

void perform_LLA2ECEF(real_T lla[3], real_T p_ecef[3]);

void perform_LLA2ECEF_api(const mxArray *prhs, const mxArray **plhs);

void perform_body2ENU(real32_T p_body[3], real32_T T_enu_body[16],
                      real32_T p_enu[3]);

void perform_body2ENU_api(const mxArray *const prhs[2], const mxArray **plhs);

void perform_cam2body(real32_T p_camera[3], real32_T T_body_camera[16],
                      real32_T p_body[3]);

void perform_cam2body_api(const mxArray *const prhs[2], const mxArray **plhs);

void perform_point_transform(real32_T T_ab[16], real32_T p_b[3],
                             real32_T p_a[3]);

void perform_point_transform_api(const mxArray *const prhs[2],
                                 const mxArray **plhs);

#endif
// End of code generation (_coder_frame_transformations_api.h)
