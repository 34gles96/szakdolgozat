//
// Academic License - for use in teaching, academic research, and meeting
// course requirements at degree granting institutions only.  Not for
// government, commercial, or other organizational use.
//
// createTransfromCam2Body.h
//
// Code generation for function 'createTransfromCam2Body'
//

#ifndef CREATETRANSFROMCAM2BODY_H
#define CREATETRANSFROMCAM2BODY_H

// Include files
#include "rtwtypes.h"
#include <cstddef>
#include <cstdlib>

// Function Declarations
extern void createTransfromCam2Body(const float x_c_in_b[3],
                                    const float y_c_in_b[3],
                                    const float z_c_in_b[3],
                                    const float origin_c_in_b[3],
                                    float T_b_c[16]);

#endif
// End of code generation (createTransfromCam2Body.h)
