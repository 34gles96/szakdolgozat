//
// Academic License - for use in teaching, academic research, and meeting
// course requirements at degree granting institutions only.  Not for
// government, commercial, or other organizational use.
//
// create_cam2body_transform.h
//
// Code generation for function 'create_cam2body_transform'
//

#ifndef CREATE_CAM2BODY_TRANSFORM_H
#define CREATE_CAM2BODY_TRANSFORM_H

// Include files
#include "rtwtypes.h"
#include <cstddef>
#include <cstdlib>

// Function Declarations
extern void create_cam2body_transform(const float R_body_camera[9],
                                      const float p_body_camera[3],
                                      double T_body_camera[16]);

#endif
// End of code generation (create_cam2body_transform.h)
