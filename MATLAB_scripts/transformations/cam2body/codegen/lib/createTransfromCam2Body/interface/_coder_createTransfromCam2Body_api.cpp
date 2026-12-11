//
// Academic License - for use in teaching, academic research, and meeting
// course requirements at degree granting institutions only.  Not for
// government, commercial, or other organizational use.
//
// _coder_createTransfromCam2Body_api.cpp
//
// Code generation for function 'createTransfromCam2Body'
//

// Include files
#include "_coder_createTransfromCam2Body_api.h"
#include "_coder_createTransfromCam2Body_mex.h"

// Variable Definitions
emlrtCTX emlrtRootTLSGlobal{nullptr};

emlrtContext emlrtContextGlobal{
    true,                                                 // bFirstTime
    false,                                                // bInitialized
    131643U,                                              // fVersionInfo
    nullptr,                                              // fErrorFunction
    "createTransfromCam2Body",                            // fFunctionName
    nullptr,                                              // fRTCallStack
    false,                                                // bDebugMode
    {2045744189U, 2170104910U, 2743257031U, 4284093946U}, // fSigWrd
    nullptr                                               // fSigMem
};

// Function Declarations
static real32_T (*b_emlrt_marshallIn(const emlrtStack &sp, const mxArray *src,
                                     const emlrtMsgIdentifier *msgId))[3];

static real32_T (*emlrt_marshallIn(const emlrtStack &sp,
                                   const mxArray *b_nullptr,
                                   const char_T *identifier))[3];

static real32_T (*emlrt_marshallIn(const emlrtStack &sp, const mxArray *u,
                                   const emlrtMsgIdentifier *parentId))[3];

static const mxArray *emlrt_marshallOut(const real32_T u[16]);

// Function Definitions
static real32_T (*b_emlrt_marshallIn(const emlrtStack &sp, const mxArray *src,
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

static real32_T (*emlrt_marshallIn(const emlrtStack &sp,
                                   const mxArray *b_nullptr,
                                   const char_T *identifier))[3]
{
  emlrtMsgIdentifier thisId;
  real32_T(*y)[3];
  thisId.fIdentifier = const_cast<const char_T *>(identifier);
  thisId.fParent = nullptr;
  thisId.bParentIsCell = false;
  y = emlrt_marshallIn(sp, emlrtAlias(b_nullptr), &thisId);
  emlrtDestroyArray(&b_nullptr);
  return y;
}

static real32_T (*emlrt_marshallIn(const emlrtStack &sp, const mxArray *u,
                                   const emlrtMsgIdentifier *parentId))[3]
{
  real32_T(*y)[3];
  y = b_emlrt_marshallIn(sp, emlrtAlias(u), parentId);
  emlrtDestroyArray(&u);
  return y;
}

static const mxArray *emlrt_marshallOut(const real32_T u[16])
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

void createTransfromCam2Body_api(const mxArray *const prhs[4],
                                 const mxArray **plhs)
{
  emlrtStack st{
      nullptr, // site
      nullptr, // tls
      nullptr  // prev
  };
  real32_T(*T_b_c)[16];
  real32_T(*origin_c_in_b)[3];
  real32_T(*x_c_in_b)[3];
  real32_T(*y_c_in_b)[3];
  real32_T(*z_c_in_b)[3];
  st.tls = emlrtRootTLSGlobal;
  T_b_c = (real32_T(*)[16])mxMalloc(sizeof(real32_T[16]));
  // Marshall function inputs
  x_c_in_b = emlrt_marshallIn(st, emlrtAlias(prhs[0]), "x_c_in_b");
  y_c_in_b = emlrt_marshallIn(st, emlrtAlias(prhs[1]), "y_c_in_b");
  z_c_in_b = emlrt_marshallIn(st, emlrtAlias(prhs[2]), "z_c_in_b");
  origin_c_in_b = emlrt_marshallIn(st, emlrtAlias(prhs[3]), "origin_c_in_b");
  // Invoke the target function
  createTransfromCam2Body(*x_c_in_b, *y_c_in_b, *z_c_in_b, *origin_c_in_b,
                          *T_b_c);
  // Marshall function outputs
  *plhs = emlrt_marshallOut(*T_b_c);
}

void createTransfromCam2Body_atexit()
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
  createTransfromCam2Body_xil_terminate();
  createTransfromCam2Body_xil_shutdown();
  emlrtExitTimeCleanup(&emlrtContextGlobal);
}

void createTransfromCam2Body_initialize()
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

void createTransfromCam2Body_terminate()
{
  emlrtDestroyRootTLS(&emlrtRootTLSGlobal);
}

// End of code generation (_coder_createTransfromCam2Body_api.cpp)
