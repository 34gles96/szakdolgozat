//
// Academic License - for use in teaching, academic research, and meeting
// course requirements at degree granting institutions only.  Not for
// government, commercial, or other organizational use.
//
// perform_cam2body.h
//
// Code generation for function 'perform_cam2body'
//

#ifndef PERFORM_CAM2BODY_H
#define PERFORM_CAM2BODY_H

// Include files
#include "rtwtypes.h"
#include <cstddef>
#include <cstdlib>

// Function Declarations
extern void perform_cam2body(const float p_camera[3],
                             const float T_body_camera[16], float p_body[3]);

#endif
// End of code generation (perform_cam2body.h)
