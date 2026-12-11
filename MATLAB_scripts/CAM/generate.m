
clear;
clc;

%% =========================================================
% 1. MATLAB CODER CONFIGURATION
% ==========================================================

% Create a static-library code generation configuration
cfg = coder.config('lib');

% Generate C++ instead of C
cfg.TargetLang = 'C++';

% Generate HTML code generation report
cfg.GenerateReport = true;


%% =========================================================
% 2. INITIALIZATION FUNCTION INPUT TYPES
% ==========================================================
%
% Function:
%
% T_body_camera = initializeCameraToCoGTransform( ...
%     camera_pos_V, camera_dir_V, camera_up_V, cog_pos_V)
%
% All inputs:
%   3x1 double vectors
%
% Output:
%   4x4 double homogeneous transformation matrix
%
% BeamNG vehicle convention:
%   X = left
%   Y = backward
%   Z = up
%
% EKF body convention:
%   X = forward
%   Y = left
%   Z = up
% ==========================================================

camera_pos_type = coder.typeof(0.0, [3 1]);
camera_dir_type = coder.typeof(0.0, [3 1]);
camera_up_type  = coder.typeof(0.0, [3 1]);
cog_pos_type    = coder.typeof(0.0, [3 1]);


%% =========================================================
% 3. TRANSFORMATION FUNCTION INPUT TYPES
% ==========================================================
%
% Function:
%
% p_body = transformCameraToCoG( ...
%     p_camera, T_body_camera)
%
% Inputs:
%   p_camera     : 3x1 double
%   T_body_camera: 4x4 double
%
% Output:
%   p_body       : 3x1 double
% ==========================================================

p_camera_type = coder.typeof(0.0, [3 1]);

T_body_camera_type = coder.typeof(0.0, [4 4]);


%% BODY -> ENU TRANSFORMATION INPUT TYPES

p_body_type    = coder.typeof(0.0, [3 1]);
p_cog_enu_type = coder.typeof(0.0, [3 1]);
q_type         = coder.typeof(0.0, [4 1]);


%% =========================================================
% 4. GENERATE STATIC C++ LIBRARY
% ==========================================================
%
% Generate BOTH functions into ONE library.
%
% Library name:
%   camera_transform
%
% Each function has its own input type specification.
% ==========================================================

codegen( ...
    '-config', cfg, ...
    '-o', 'camera_transform', ...
    ...
    'initializeCameraToCoGTransform', ...
    '-args', { ...
        camera_pos_type, ...
        camera_dir_type, ...
        camera_up_type, ...
        cog_pos_type ...
    }, ...
    ...
    'transformCameraToCoG', ...
    '-args', { ...
        p_camera_type, ...
        T_body_camera_type ...
    }, ...
    ...
    'transformBodyToENU', ...
    '-args', { ...
        p_body_type, ...
        p_cog_enu_type, ...
        q_type ...
    } ...
);


%% =========================================================
% 5. FINISHED
% ==========================================================

disp('==========================================');
disp('Camera transformation code generation done');
disp('Generated C++ static library: camera_transform');
disp('Entry points:');
disp('  initializeCameraToCoGTransform');
disp('  transformCameraToCoG');
disp('  transformBodyToENU');
disp('==========================================');
