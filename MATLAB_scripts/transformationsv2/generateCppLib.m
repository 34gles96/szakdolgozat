% generate.m
% Generates one static C++ library for the frame transformation functions.
%
% Precision strategy:
%   - Global/geodetic calculations: double
%   - Camera/body/local calculations: single
%
% Run this script from the folder containing all .m source files.

clear;
clc;

%% =========================================================
%  STATIC C++ LIBRARY CONFIGURATION
% ==========================================================

cfg = coder.config('lib');

% Generate C++ instead of C
cfg.TargetLang = 'C++';

% Generate MATLAB Coder report
cfg.GenerateReport = true;



%% =========================================================
% DOUBLE TYPES
% ==========================================================

vec3_double = coder.typeof(0.0, [3 1], [false false]);
mat4_double = coder.typeof(0.0, [4 4], [false false]);


%% =========================================================
% FLOAT / SINGLE TYPES
% ==========================================================

vec3_float = coder.typeof(single(0.0), [3 1], [false false]);
mat3_float = coder.typeof(single(0.0), [3 3], [false false]);
mat4_float = coder.typeof(single(0.0), [4 4], [false false]);


%% =========================================================
% CODEGEN ARGUMENTS
% ==========================================================
%% =========================================================
% CODEGEN ARGUMENTS
% ==========================================================

args = {'-config', cfg, ...
        '-o', 'frame_transformations'};

% Global / geodetic functions - double
args = [args, ...
    {'perform_LLA2ECEF', ...
     '-args', {vec3_double}}];

args = [args, ...
    {'create_ECEF2ENU_transform', ...
     '-args', {vec3_double}}];

args = [args, ...
    {'perform_ECEF2ENU', ...
     '-args', {vec3_double, mat4_double}}];


% Camera / body / local functions - float
args = [args, ...
    {'create_cam2body_transform', ...
     '-args', {mat3_float, vec3_float}}];

args = [args, ...
    {'perform_cam2body', ...
     '-args', {vec3_float, mat4_float}}];

args = [args, ...
    {'create_body2ENU_transform', ...
     '-args', {mat3_float, vec3_float}}];

args = [args, ...
    {'perform_body2ENU', ...
     '-args', {vec3_float, mat4_float}}];


% Generic transformation functions - float
args = [args, ...
    {'perform_point_transform', ...
     '-args', {mat4_float, vec3_float}}];

args = [args, ...
    {'compose_rigid_transforms', ...
     '-args', {mat4_float, mat4_float}}];

args = [args, ...
    {'invert_rigid_transform', ...
     '-args', {mat4_float}}];




%% =========================================================
% GENERATE STATIC C++ LIBRARY
% ==========================================================

codegen(args{:});


%% =========================================================
% FINISHED
% ==========================================================

disp('Static C++ library generation finished.');
disp('Library name: frame_transformations');