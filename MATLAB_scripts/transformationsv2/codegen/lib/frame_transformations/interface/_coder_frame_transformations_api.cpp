//
// Academic License - for use in teaching, academic research, and meeting
// course requirements at degree granting institutions only.  Not for
// government, commercial, or other organizational use.
//
// _coder_frame_transformations_api.cpp
//
// Code generation for function 'perform_LLA2ECEF'
//

// Include files
#include "_coder_frame_transformations_api.h"
#include "_coder_frame_transformations_mex.h"

// Variable Definitions
emlrtCTX emlrtRootTLSGlobal{nullptr};

emlrtContext emlrtContextGlobal{
    true,                                                 // bFirstTime
    false,                                                // bInitialized
    131643U,                                              // fVersionInfo
    nullptr,                                              // fErrorFunction
    "frame_transformations",                              // fFunctionName
    nullptr,                                              // fRTCallStack
    false,                                                // bDebugMode
    {2045744189U, 2170104910U, 2743257031U, 4284093946U}, // fSigWrd
    nullptr                                               // fSigMem
};

// Function Declarations
static real_T (*b_emlrt_marshallIn(const emlrtStack &sp,
                                   const mxArray *b_nullptr,
                                   const char_T *identifier))[16];

static real_T (*b_emlrt_marshallIn(const emlrtStack &sp, const mxArray *u,
                                   const emlrtMsgIdentifier *parentId))[16];

static const mxArray *b_emlrt_marshallOut(const real32_T u[16]);

static const mxArray *b_emlrt_marshallOut(const real_T u[16]);

static real32_T (*c_emlrt_marshallIn(const emlrtStack &sp,
                                     const mxArray *b_nullptr,
                                     const char_T *identifier))[9];

static real32_T (*c_emlrt_marshallIn(const emlrtStack &sp, const mxArray *u,
                                     const emlrtMsgIdentifier *parentId))[9];

static real32_T (*d_emlrt_marshallIn(const emlrtStack &sp,
                                     const mxArray *b_nullptr,
                                     const char_T *identifier))[3];

static real32_T (*d_emlrt_marshallIn(const emlrtStack &sp, const mxArray *u,
                                     const emlrtMsgIdentifier *parentId))[3];

static real32_T (*e_emlrt_marshallIn(const emlrtStack &sp,
                                     const mxArray *b_nullptr,
                                     const char_T *identifier))[16];

static real32_T (*e_emlrt_marshallIn(const emlrtStack &sp, const mxArray *u,
                                     const emlrtMsgIdentifier *parentId))[16];

static real_T (*emlrt_marshallIn(const emlrtStack &sp, const mxArray *b_nullptr,
                                 const char_T *identifier))[3];

static real_T (*emlrt_marshallIn(const emlrtStack &sp, const mxArray *u,
                                 const emlrtMsgIdentifier *parentId))[3];

static const mxArray *emlrt_marshallOut(const real_T u[3]);

static const mxArray *emlrt_marshallOut(const real32_T u[3]);

static real_T (*f_emlrt_marshallIn(const emlrtStack &sp, const mxArray *src,
                                   const emlrtMsgIdentifier *msgId))[3];

static real_T (*g_emlrt_marshallIn(const emlrtStack &sp, const mxArray *src,
                                   const emlrtMsgIdentifier *msgId))[16];

static real32_T (*h_emlrt_marshallIn(const emlrtStack &sp, const mxArray *src,
                                     const emlrtMsgIdentifier *msgId))[9];

static real32_T (*i_emlrt_marshallIn(const emlrtStack &sp, const mxArray *src,
                                     const emlrtMsgIdentifier *msgId))[3];

static real32_T (*j_emlrt_marshallIn(const emlrtStack &sp, const mxArray *src,
                                     const emlrtMsgIdentifier *msgId))[16];

// Function Definitions
static real_T (*b_emlrt_marshallIn(const emlrtStack &sp,
                                   const mxArray *b_nullptr,
                                   const char_T *identifier))[16]
{
  emlrtMsgIdentifier thisId;
  real_T(*y)[16];
  thisId.fIdentifier = const_cast<const char_T *>(identifier);
  thisId.fParent = nullptr;
  thisId.bParentIsCell = false;
  y = b_emlrt_marshallIn(sp, emlrtAlias(b_nullptr), &thisId);
  emlrtDestroyArray(&b_nullptr);
  return y;
}

static real_T (*b_emlrt_marshallIn(const emlrtStack &sp, const mxArray *u,
                                   const emlrtMsgIdentifier *parentId))[16]
{
  real_T(*y)[16];
  y = g_emlrt_marshallIn(sp, emlrtAlias(u), parentId);
  emlrtDestroyArray(&u);
  return y;
}

static const mxArray *b_emlrt_marshallOut(const real_T u[16])
{
  static const int32_T iv[2]{0, 0};
  static const int32_T iv1[2]{4, 4};
  const mxArray *m;
  const mxArray *y;
  y = nullptr;
  m = emlrtCreateNumericArray(2, (const void *)&iv[0], mxDOUBLE_CLASS, mxREAL);
  emlrtMxSetData((mxArray *)m, (void *)&u[0]);
  emlrtSetDimensions((mxArray *)m, &iv1[0], 2);
  emlrtAssign(&y, m);
  return y;
}

static const mxArray *b_emlrt_marshallOut(const real32_T u[16])
{
  static const int32_T iv[2]{0, 0};
  static const int32_T iv1[2]{4, 4};
  const mxArray *m;
  const mxArray *y;
  y = nullptr;
  m = emlrtCreateNumericArray(2, (const void *)&iv[0], mxSINGLE_CLASS, mxREAL);
  emlrtMxSetData((mxArray *)m, (void *)&u[0]);
  emlrtSetDimensions((mxArray *)m, &iv1[0], 2);
  emlrtAssign(&y, m);
  return y;
}

static real32_T (*c_emlrt_marshallIn(const emlrtStack &sp,
                                     const mxArray *b_nullptr,
                                     const char_T *identifier))[9]
{
  emlrtMsgIdentifier thisId;
  real32_T(*y)[9];
  thisId.fIdentifier = const_cast<const char_T *>(identifier);
  thisId.fParent = nullptr;
  thisId.bParentIsCell = false;
  y = c_emlrt_marshallIn(sp, emlrtAlias(b_nullptr), &thisId);
  emlrtDestroyArray(&b_nullptr);
  return y;
}

static real32_T (*c_emlrt_marshallIn(const emlrtStack &sp, const mxArray *u,
                                     const emlrtMsgIdentifier *parentId))[9]
{
  real32_T(*y)[9];
  y = h_emlrt_marshallIn(sp, emlrtAlias(u), parentId);
  emlrtDestroyArray(&u);
  return y;
}

static real32_T (*d_emlrt_marshallIn(const emlrtStack &sp, const mxArray *u,
                                     const emlrtMsgIdentifier *parentId))[3]
{
  real32_T(*y)[3];
  y = i_emlrt_marshallIn(sp, emlrtAlias(u), parentId);
  emlrtDestroyArray(&u);
  return y;
}

static real32_T (*d_emlrt_marshallIn(const emlrtStack &sp,
                                     const mxArray *b_nullptr,
                                     const char_T *identifier))[3]
{
  emlrtMsgIdentifier thisId;
  real32_T(*y)[3];
  thisId.fIdentifier = const_cast<const char_T *>(identifier);
  thisId.fParent = nullptr;
  thisId.bParentIsCell = false;
  y = d_emlrt_marshallIn(sp, emlrtAlias(b_nullptr), &thisId);
  emlrtDestroyArray(&b_nullptr);
  return y;
}

static real32_T (*e_emlrt_marshallIn(const emlrtStack &sp, const mxArray *u,
                                     const emlrtMsgIdentifier *parentId))[16]
{
  real32_T(*y)[16];
  y = j_emlrt_marshallIn(sp, emlrtAlias(u), parentId);
  emlrtDestroyArray(&u);
  return y;
}

static real32_T (*e_emlrt_marshallIn(const emlrtStack &sp,
                                     const mxArray *b_nullptr,
                                     const char_T *identifier))[16]
{
  emlrtMsgIdentifier thisId;
  real32_T(*y)[16];
  thisId.fIdentifier = const_cast<const char_T *>(identifier);
  thisId.fParent = nullptr;
  thisId.bParentIsCell = false;
  y = e_emlrt_marshallIn(sp, emlrtAlias(b_nullptr), &thisId);
  emlrtDestroyArray(&b_nullptr);
  return y;
}

static real_T (*emlrt_marshallIn(const emlrtStack &sp, const mxArray *b_nullptr,
                                 const char_T *identifier))[3]
{
  emlrtMsgIdentifier thisId;
  real_T(*y)[3];
  thisId.fIdentifier = const_cast<const char_T *>(identifier);
  thisId.fParent = nullptr;
  thisId.bParentIsCell = false;
  y = emlrt_marshallIn(sp, emlrtAlias(b_nullptr), &thisId);
  emlrtDestroyArray(&b_nullptr);
  return y;
}

static real_T (*emlrt_marshallIn(const emlrtStack &sp, const mxArray *u,
                                 const emlrtMsgIdentifier *parentId))[3]
{
  real_T(*y)[3];
  y = f_emlrt_marshallIn(sp, emlrtAlias(u), parentId);
  emlrtDestroyArray(&u);
  return y;
}

static const mxArray *emlrt_marshallOut(const real_T u[3])
{
  static const int32_T i{0};
  static const int32_T i1{3};
  const mxArray *m;
  const mxArray *y;
  y = nullptr;
  m = emlrtCreateNumericArray(1, (const void *)&i, mxDOUBLE_CLASS, mxREAL);
  emlrtMxSetData((mxArray *)m, (void *)&u[0]);
  emlrtSetDimensions((mxArray *)m, &i1, 1);
  emlrtAssign(&y, m);
  return y;
}

static const mxArray *emlrt_marshallOut(const real32_T u[3])
{
  static const int32_T i{0};
  static const int32_T i1{3};
  const mxArray *m;
  const mxArray *y;
  y = nullptr;
  m = emlrtCreateNumericArray(1, (const void *)&i, mxSINGLE_CLASS, mxREAL);
  emlrtMxSetData((mxArray *)m, (void *)&u[0]);
  emlrtSetDimensions((mxArray *)m, &i1, 1);
  emlrtAssign(&y, m);
  return y;
}

static real_T (*f_emlrt_marshallIn(const emlrtStack &sp, const mxArray *src,
                                   const emlrtMsgIdentifier *msgId))[3]
{
  static const int32_T dims{3};
  real_T(*ret)[3];
  int32_T i;
  boolean_T b{false};
  emlrtCheckVsBuiltInR2012b((emlrtConstCTX)&sp, msgId, src, "double", false, 1U,
                            (const void *)&dims, &b, &i);
  ret = (real_T(*)[3])emlrtMxGetData(src);
  emlrtDestroyArray(&src);
  return ret;
}

static real_T (*g_emlrt_marshallIn(const emlrtStack &sp, const mxArray *src,
                                   const emlrtMsgIdentifier *msgId))[16]
{
  static const int32_T dims[2]{4, 4};
  real_T(*ret)[16];
  int32_T iv[2];
  boolean_T bv[2]{false, false};
  emlrtCheckVsBuiltInR2012b((emlrtConstCTX)&sp, msgId, src, "double", false, 2U,
                            (const void *)&dims[0], &bv[0], &iv[0]);
  ret = (real_T(*)[16])emlrtMxGetData(src);
  emlrtDestroyArray(&src);
  return ret;
}

static real32_T (*h_emlrt_marshallIn(const emlrtStack &sp, const mxArray *src,
                                     const emlrtMsgIdentifier *msgId))[9]
{
  static const int32_T dims[2]{3, 3};
  int32_T iv[2];
  real32_T(*ret)[9];
  boolean_T bv[2]{false, false};
  emlrtCheckVsBuiltInR2012b((emlrtConstCTX)&sp, msgId, src, "single", false, 2U,
                            (const void *)&dims[0], &bv[0], &iv[0]);
  ret = (real32_T(*)[9])emlrtMxGetData(src);
  emlrtDestroyArray(&src);
  return ret;
}

static real32_T (*i_emlrt_marshallIn(const emlrtStack &sp, const mxArray *src,
                                     const emlrtMsgIdentifier *msgId))[3]
{
  static const int32_T dims{3};
  int32_T i;
  real32_T(*ret)[3];
  boolean_T b{false};
  emlrtCheckVsBuiltInR2012b((emlrtConstCTX)&sp, msgId, src, "single", false, 1U,
                            (const void *)&dims, &b, &i);
  ret = (real32_T(*)[3])emlrtMxGetData(src);
  emlrtDestroyArray(&src);
  return ret;
}

static real32_T (*j_emlrt_marshallIn(const emlrtStack &sp, const mxArray *src,
                                     const emlrtMsgIdentifier *msgId))[16]
{
  static const int32_T dims[2]{4, 4};
  int32_T iv[2];
  real32_T(*ret)[16];
  boolean_T bv[2]{false, false};
  emlrtCheckVsBuiltInR2012b((emlrtConstCTX)&sp, msgId, src, "single", false, 2U,
                            (const void *)&dims[0], &bv[0], &iv[0]);
  ret = (real32_T(*)[16])emlrtMxGetData(src);
  emlrtDestroyArray(&src);
  return ret;
}

void compose_rigid_transforms_api(const mxArray *const prhs[2],
                                  const mxArray **plhs)
{
  emlrtStack st{
      nullptr, // site
      nullptr, // tls
      nullptr  // prev
  };
  real32_T(*T_ab)[16];
  real32_T(*T_ac)[16];
  real32_T(*T_bc)[16];
  st.tls = emlrtRootTLSGlobal;
  T_ac = (real32_T(*)[16])mxMalloc(sizeof(real32_T[16]));
  // Marshall function inputs
  T_ab = e_emlrt_marshallIn(st, emlrtAlias(prhs[0]), "T_ab");
  T_bc = e_emlrt_marshallIn(st, emlrtAlias(prhs[1]), "T_bc");
  // Invoke the target function
  compose_rigid_transforms(*T_ab, *T_bc, *T_ac);
  // Marshall function outputs
  *plhs = b_emlrt_marshallOut(*T_ac);
}

void create_ECEF2ENU_transform_api(const mxArray *prhs, const mxArray **plhs)
{
  emlrtStack st{
      nullptr, // site
      nullptr, // tls
      nullptr  // prev
  };
  real_T(*T_enu_ecef)[16];
  real_T(*refLla)[3];
  st.tls = emlrtRootTLSGlobal;
  T_enu_ecef = (real_T(*)[16])mxMalloc(sizeof(real_T[16]));
  // Marshall function inputs
  refLla = emlrt_marshallIn(st, emlrtAlias(prhs), "refLla");
  // Invoke the target function
  create_ECEF2ENU_transform(*refLla, *T_enu_ecef);
  // Marshall function outputs
  *plhs = b_emlrt_marshallOut(*T_enu_ecef);
}

void create_body2ENU_transform_api(const mxArray *const prhs[2],
                                   const mxArray **plhs)
{
  emlrtStack st{
      nullptr, // site
      nullptr, // tls
      nullptr  // prev
  };
  real_T(*T_enu_body)[16];
  real32_T(*R_enu_body)[9];
  real32_T(*p_enu_body)[3];
  st.tls = emlrtRootTLSGlobal;
  T_enu_body = (real_T(*)[16])mxMalloc(sizeof(real_T[16]));
  // Marshall function inputs
  R_enu_body = c_emlrt_marshallIn(st, emlrtAlias(prhs[0]), "R_enu_body");
  p_enu_body = d_emlrt_marshallIn(st, emlrtAlias(prhs[1]), "p_enu_body");
  // Invoke the target function
  create_body2ENU_transform(*R_enu_body, *p_enu_body, *T_enu_body);
  // Marshall function outputs
  *plhs = b_emlrt_marshallOut(*T_enu_body);
}

void create_cam2body_transform_api(const mxArray *const prhs[2],
                                   const mxArray **plhs)
{
  emlrtStack st{
      nullptr, // site
      nullptr, // tls
      nullptr  // prev
  };
  real_T(*T_body_camera)[16];
  real32_T(*R_body_camera)[9];
  real32_T(*p_body_camera)[3];
  st.tls = emlrtRootTLSGlobal;
  T_body_camera = (real_T(*)[16])mxMalloc(sizeof(real_T[16]));
  // Marshall function inputs
  R_body_camera = c_emlrt_marshallIn(st, emlrtAlias(prhs[0]), "R_body_camera");
  p_body_camera = d_emlrt_marshallIn(st, emlrtAlias(prhs[1]), "p_body_camera");
  // Invoke the target function
  create_cam2body_transform(*R_body_camera, *p_body_camera, *T_body_camera);
  // Marshall function outputs
  *plhs = b_emlrt_marshallOut(*T_body_camera);
}

void frame_transformations_atexit()
{
  emlrtStack st{
      nullptr, // site
      nullptr, // tls
      nullptr  // prev
  };
  mexFunctionCreateRootTLS();
  st.tls = emlrtRootTLSGlobal;
  emlrtEnterRtStackR2012b(&st);
  emlrtDestroyRootTLS(&emlrtRootTLSGlobal);
  frame_transformations_xil_terminate();
  frame_transformations_xil_shutdown();
  emlrtExitTimeCleanup(&emlrtContextGlobal);
}

void frame_transformations_initialize()
{
  emlrtStack st{
      nullptr, // site
      nullptr, // tls
      nullptr  // prev
  };
  mexFunctionCreateRootTLS();
  st.tls = emlrtRootTLSGlobal;
  emlrtClearAllocCountR2012b(&st, false, 0U, nullptr);
  emlrtEnterRtStackR2012b(&st);
  emlrtFirstTimeR2012b(emlrtRootTLSGlobal);
}

void frame_transformations_terminate()
{
  emlrtDestroyRootTLS(&emlrtRootTLSGlobal);
}

void invert_rigid_transform_api(const mxArray *prhs, const mxArray **plhs)
{
  emlrtStack st{
      nullptr, // site
      nullptr, // tls
      nullptr  // prev
  };
  real_T(*T_ba)[16];
  real32_T(*T_ab)[16];
  st.tls = emlrtRootTLSGlobal;
  T_ba = (real_T(*)[16])mxMalloc(sizeof(real_T[16]));
  // Marshall function inputs
  T_ab = e_emlrt_marshallIn(st, emlrtAlias(prhs), "T_ab");
  // Invoke the target function
  invert_rigid_transform(*T_ab, *T_ba);
  // Marshall function outputs
  *plhs = b_emlrt_marshallOut(*T_ba);
}

void perform_ECEF2ENU_api(const mxArray *const prhs[2], const mxArray **plhs)
{
  emlrtStack st{
      nullptr, // site
      nullptr, // tls
      nullptr  // prev
  };
  real_T(*T_enu_ecef)[16];
  real_T(*p_ecef)[3];
  real_T(*p_enu)[3];
  st.tls = emlrtRootTLSGlobal;
  p_enu = (real_T(*)[3])mxMalloc(sizeof(real_T[3]));
  // Marshall function inputs
  p_ecef = emlrt_marshallIn(st, emlrtAlias(prhs[0]), "p_ecef");
  T_enu_ecef = b_emlrt_marshallIn(st, emlrtAlias(prhs[1]), "T_enu_ecef");
  // Invoke the target function
  perform_ECEF2ENU(*p_ecef, *T_enu_ecef, *p_enu);
  // Marshall function outputs
  *plhs = emlrt_marshallOut(*p_enu);
}

void perform_LLA2ECEF_api(const mxArray *prhs, const mxArray **plhs)
{
  emlrtStack st{
      nullptr, // site
      nullptr, // tls
      nullptr  // prev
  };
  real_T(*lla)[3];
  real_T(*p_ecef)[3];
  st.tls = emlrtRootTLSGlobal;
  p_ecef = (real_T(*)[3])mxMalloc(sizeof(real_T[3]));
  // Marshall function inputs
  lla = emlrt_marshallIn(st, emlrtAlias(prhs), "lla");
  // Invoke the target function
  perform_LLA2ECEF(*lla, *p_ecef);
  // Marshall function outputs
  *plhs = emlrt_marshallOut(*p_ecef);
}

void perform_body2ENU_api(const mxArray *const prhs[2], const mxArray **plhs)
{
  emlrtStack st{
      nullptr, // site
      nullptr, // tls
      nullptr  // prev
  };
  real32_T(*T_enu_body)[16];
  real32_T(*p_body)[3];
  real32_T(*p_enu)[3];
  st.tls = emlrtRootTLSGlobal;
  p_enu = (real32_T(*)[3])mxMalloc(sizeof(real32_T[3]));
  // Marshall function inputs
  p_body = d_emlrt_marshallIn(st, emlrtAlias(prhs[0]), "p_body");
  T_enu_body = e_emlrt_marshallIn(st, emlrtAlias(prhs[1]), "T_enu_body");
  // Invoke the target function
  perform_body2ENU(*p_body, *T_enu_body, *p_enu);
  // Marshall function outputs
  *plhs = emlrt_marshallOut(*p_enu);
}

void perform_cam2body_api(const mxArray *const prhs[2], const mxArray **plhs)
{
  emlrtStack st{
      nullptr, // site
      nullptr, // tls
      nullptr  // prev
  };
  real32_T(*T_body_camera)[16];
  real32_T(*p_body)[3];
  real32_T(*p_camera)[3];
  st.tls = emlrtRootTLSGlobal;
  p_body = (real32_T(*)[3])mxMalloc(sizeof(real32_T[3]));
  // Marshall function inputs
  p_camera = d_emlrt_marshallIn(st, emlrtAlias(prhs[0]), "p_camera");
  T_body_camera = e_emlrt_marshallIn(st, emlrtAlias(prhs[1]), "T_body_camera");
  // Invoke the target function
  perform_cam2body(*p_camera, *T_body_camera, *p_body);
  // Marshall function outputs
  *plhs = emlrt_marshallOut(*p_body);
}

void perform_point_transform_api(const mxArray *const prhs[2],
                                 const mxArray **plhs)
{
  emlrtStack st{
      nullptr, // site
      nullptr, // tls
      nullptr  // prev
  };
  real32_T(*T_ab)[16];
  real32_T(*p_a)[3];
  real32_T(*p_b)[3];
  st.tls = emlrtRootTLSGlobal;
  p_a = (real32_T(*)[3])mxMalloc(sizeof(real32_T[3]));
  // Marshall function inputs
  T_ab = e_emlrt_marshallIn(st, emlrtAlias(prhs[0]), "T_ab");
  p_b = d_emlrt_marshallIn(st, emlrtAlias(prhs[1]), "p_b");
  // Invoke the target function
  perform_point_transform(*T_ab, *p_b, *p_a);
  // Marshall function outputs
  *plhs = emlrt_marshallOut(*p_a);
}

// End of code generation (_coder_frame_transformations_api.cpp)
