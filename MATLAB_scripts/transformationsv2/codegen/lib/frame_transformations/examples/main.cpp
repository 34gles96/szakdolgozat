//
// Academic License - for use in teaching, academic research, and meeting
// course requirements at degree granting institutions only.  Not for
// government, commercial, or other organizational use.
//
// main.cpp
//
// Code generation for function 'main'
//

/*************************************************************************/
/* This automatically generated example C++ main file shows how to call  */
/* entry-point functions that MATLAB Coder generated. You must customize */
/* this file for your application. Do not modify this file directly.     */
/* Instead, make a copy of this file, modify it, and integrate it into   */
/* your development environment.                                         */
/*                                                                       */
/* This file initializes entry-point function arguments to a default     */
/* size and value before calling the entry-point functions. It does      */
/* not store or use any values returned from the entry-point functions.  */
/* If necessary, it does pre-allocate memory for returned values.        */
/* You can use this file as a starting point for a main function that    */
/* you can deploy in your application.                                   */
/*                                                                       */
/* After you copy the file, and before you deploy it, you must make the  */
/* following changes:                                                    */
/* * For variable-size function arguments, change the example sizes to   */
/* the sizes that your application requires.                             */
/* * Change the example values of function arguments to the values that  */
/* your application requires.                                            */
/* * If the entry-point functions return values, store these values or   */
/* otherwise use them as required by your application.                   */
/*                                                                       */
/*************************************************************************/

// Include files
#include "main.h"
#include "compose_rigid_transforms.h"
#include "create_ECEF2ENU_transform.h"
#include "create_body2ENU_transform.h"
#include "create_cam2body_transform.h"
#include "frame_transformations_terminate.h"
#include "invert_rigid_transform.h"
#include "perform_ECEF2ENU.h"
#include "perform_LLA2ECEF.h"
#include "perform_body2ENU.h"
#include "perform_cam2body.h"
#include "perform_point_transform.h"

// Function Declarations
static void argInit_3x1_real32_T(float result[3]);

static void argInit_3x1_real_T(double result[3]);

static void argInit_3x3_real32_T(float result[9]);

static void argInit_4x4_real32_T(float result[16]);

static void argInit_4x4_real_T(double result[16]);

static float argInit_real32_T();

static double argInit_real_T();

// Function Definitions
static void argInit_3x1_real32_T(float result[3])
{
  // Loop over the array to initialize each element.
  for (int idx0{0}; idx0 < 3; idx0++) {
    // Set the value of the array element.
    // Change this value to the value that the application requires.
    result[idx0] = argInit_real32_T();
  }
}

static void argInit_3x1_real_T(double result[3])
{
  // Loop over the array to initialize each element.
  for (int idx0{0}; idx0 < 3; idx0++) {
    // Set the value of the array element.
    // Change this value to the value that the application requires.
    result[idx0] = argInit_real_T();
  }
}

static void argInit_3x3_real32_T(float result[9])
{
  // Loop over the array to initialize each element.
  for (int i{0}; i < 9; i++) {
    // Set the value of the array element.
    // Change this value to the value that the application requires.
    result[i] = argInit_real32_T();
  }
}

static void argInit_4x4_real32_T(float result[16])
{
  // Loop over the array to initialize each element.
  for (int i{0}; i < 16; i++) {
    // Set the value of the array element.
    // Change this value to the value that the application requires.
    result[i] = argInit_real32_T();
  }
}

static void argInit_4x4_real_T(double result[16])
{
  // Loop over the array to initialize each element.
  for (int i{0}; i < 16; i++) {
    // Set the value of the array element.
    // Change this value to the value that the application requires.
    result[i] = argInit_real_T();
  }
}

static float argInit_real32_T()
{
  return 0.0F;
}

static double argInit_real_T()
{
  return 0.0;
}

int main(int, char **)
{
  // The initialize function is being called automatically from your entry-point
  // function. So, a call to initialize is not included here. Invoke the
  // entry-point functions.
  // You can call entry-point functions multiple times.
  main_perform_LLA2ECEF();
  main_create_ECEF2ENU_transform();
  main_perform_ECEF2ENU();
  main_create_cam2body_transform();
  main_perform_cam2body();
  main_create_body2ENU_transform();
  main_perform_body2ENU();
  main_perform_point_transform();
  main_compose_rigid_transforms();
  main_invert_rigid_transform();
  // Terminate the application.
  // You do not need to do this more than one time.
  frame_transformations_terminate();
  return 0;
}

void main_compose_rigid_transforms()
{
  float T_ab_tmp[16];
  float T_ac[16];
  // Initialize function 'compose_rigid_transforms' input arguments.
  // Initialize function input argument 'T_ab'.
  argInit_4x4_real32_T(T_ab_tmp);
  // Initialize function input argument 'T_bc'.
  // Call the entry-point 'compose_rigid_transforms'.
  compose_rigid_transforms(T_ab_tmp, T_ab_tmp, T_ac);
}

void main_create_ECEF2ENU_transform()
{
  double T_enu_ecef[16];
  double dv[3];
  // Initialize function 'create_ECEF2ENU_transform' input arguments.
  // Initialize function input argument 'refLla'.
  // Call the entry-point 'create_ECEF2ENU_transform'.
  argInit_3x1_real_T(dv);
  create_ECEF2ENU_transform(dv, T_enu_ecef);
}

void main_create_body2ENU_transform()
{
  double T_enu_body[16];
  float fv[9];
  float fv1[3];
  // Initialize function 'create_body2ENU_transform' input arguments.
  // Initialize function input argument 'R_enu_body'.
  // Initialize function input argument 'p_enu_body'.
  // Call the entry-point 'create_body2ENU_transform'.
  argInit_3x3_real32_T(fv);
  argInit_3x1_real32_T(fv1);
  create_body2ENU_transform(fv, fv1, T_enu_body);
}

void main_create_cam2body_transform()
{
  double T_body_camera[16];
  float fv[9];
  float fv1[3];
  // Initialize function 'create_cam2body_transform' input arguments.
  // Initialize function input argument 'R_body_camera'.
  // Initialize function input argument 'p_body_camera'.
  // Call the entry-point 'create_cam2body_transform'.
  argInit_3x3_real32_T(fv);
  argInit_3x1_real32_T(fv1);
  create_cam2body_transform(fv, fv1, T_body_camera);
}

void main_invert_rigid_transform()
{
  double T_ba[16];
  float fv[16];
  // Initialize function 'invert_rigid_transform' input arguments.
  // Initialize function input argument 'T_ab'.
  // Call the entry-point 'invert_rigid_transform'.
  argInit_4x4_real32_T(fv);
  invert_rigid_transform(fv, T_ba);
}

void main_perform_ECEF2ENU()
{
  double dv1[16];
  double dv[3];
  double p_enu[3];
  // Initialize function 'perform_ECEF2ENU' input arguments.
  // Initialize function input argument 'p_ecef'.
  // Initialize function input argument 'T_enu_ecef'.
  // Call the entry-point 'perform_ECEF2ENU'.
  argInit_3x1_real_T(dv);
  argInit_4x4_real_T(dv1);
  perform_ECEF2ENU(dv, dv1, p_enu);
}

void main_perform_LLA2ECEF()
{
  double dv[3];
  double p_ecef[3];
  // Initialize function 'perform_LLA2ECEF' input arguments.
  // Initialize function input argument 'lla'.
  // Call the entry-point 'perform_LLA2ECEF'.
  argInit_3x1_real_T(dv);
  perform_LLA2ECEF(dv, p_ecef);
}

void main_perform_body2ENU()
{
  float fv1[16];
  float fv[3];
  float p_enu[3];
  // Initialize function 'perform_body2ENU' input arguments.
  // Initialize function input argument 'p_body'.
  // Initialize function input argument 'T_enu_body'.
  // Call the entry-point 'perform_body2ENU'.
  argInit_3x1_real32_T(fv);
  argInit_4x4_real32_T(fv1);
  perform_body2ENU(fv, fv1, p_enu);
}

void main_perform_cam2body()
{
  float fv1[16];
  float fv[3];
  float p_body[3];
  // Initialize function 'perform_cam2body' input arguments.
  // Initialize function input argument 'p_camera'.
  // Initialize function input argument 'T_body_camera'.
  // Call the entry-point 'perform_cam2body'.
  argInit_3x1_real32_T(fv);
  argInit_4x4_real32_T(fv1);
  perform_cam2body(fv, fv1, p_body);
}

void main_perform_point_transform()
{
  float fv[16];
  float fv1[3];
  float p_a[3];
  // Initialize function 'perform_point_transform' input arguments.
  // Initialize function input argument 'T_ab'.
  // Initialize function input argument 'p_b'.
  // Call the entry-point 'perform_point_transform'.
  argInit_4x4_real32_T(fv);
  argInit_3x1_real32_T(fv1);
  perform_point_transform(fv, fv1, p_a);
}

// End of code generation (main.cpp)
