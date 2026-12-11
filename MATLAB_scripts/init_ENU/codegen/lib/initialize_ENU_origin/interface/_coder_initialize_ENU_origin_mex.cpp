//
// Academic License - for use in teaching, academic research, and meeting
// course requirements at degree granting institutions only.  Not for
// government, commercial, or other organizational use.
//
// _coder_initialize_ENU_origin_mex.cpp
//
// Code generation for function 'initialize_ENU_origin'
//

// Include files
#include "_coder_initialize_ENU_origin_mex.h"
#include "_coder_initialize_ENU_origin_api.h"

// Function Definitions
void mexFunction(int32_T nlhs, mxArray *plhs[], int32_T nrhs,
                 const mxArray *prhs[])
{
  mexAtExit(&initialize_ENU_origin_atexit);
  // Module initialization.
  initialize_ENU_origin_initialize();
  // Dispatch the entry-point.
  unsafe_initialize_ENU_origin_mexFunction(nlhs, plhs, nrhs, prhs);
  // Module termination.
  initialize_ENU_origin_terminate();
}

emlrtCTX mexFunctionCreateRootTLS()
{
  emlrtCreateRootTLSR2022a(&emlrtRootTLSGlobal, &emlrtContextGlobal, nullptr, 1,
                           nullptr, "UTF-8", true);
  return emlrtRootTLSGlobal;
}

void unsafe_initialize_ENU_origin_mexFunction(int32_T nlhs, mxArray *plhs[2],
                                              int32_T nrhs,
                                              const mxArray *prhs[1])
{
  emlrtStack st{
      nullptr, // site
      nullptr, // tls
      nullptr  // prev
  };
  const mxArray *outputs[2];
  int32_T i;
  st.tls = emlrtRootTLSGlobal;
  // Check for proper number of arguments.
  if (nrhs != 1) {
    emlrtErrMsgIdAndTxt(&st, "EMLRT:runTime:WrongNumberOfInputs", 5, 12, 1, 4,
                        21, "initialize_ENU_origin");
  }
  if (nlhs > 2) {
    emlrtErrMsgIdAndTxt(&st, "EMLRT:runTime:TooManyOutputArguments", 3, 4, 21,
                        "initialize_ENU_origin");
  }
  // Call the function.
  initialize_ENU_origin_api(prhs[0], nlhs, outputs);
  // Copy over outputs to the caller.
  if (nlhs < 1) {
    i = 1;
  } else {
    i = nlhs;
  }
  emlrtReturnArrays(i, &plhs[0], &outputs[0]);
}

// End of code generation (_coder_initialize_ENU_origin_mex.cpp)
