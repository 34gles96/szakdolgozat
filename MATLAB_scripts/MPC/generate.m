
clear;
clc;

% Fixed prediction horizon
Np = 10;

% =====================================================
% INPUT TYPES AND DIMENSIONS
% =====================================================

% Current state: [E; N; yaw; velocity]
x_current = zeros(4,1);

% Reference states over prediction horizon
refHorizon = zeros(4,Np);

% Last applied control: [steering; acceleration]
u_last_applied = zeros(2,1);

% =====================================================
% MPC PARAMETERS
% =====================================================

params = struct();

params.Np = Np;
params.Ts = 1/30;

% Example wheelbase - replace with actual value
params.L = 2.5;

% Example cost weights
params.Q = diag([10, 10, 1, 1]);
params.R = diag([0.1, 0.1]);
params.S = diag([1, 1]);

% Example limits
params.deltaMax = 0.5;
params.aMin = -3.0;
params.aMax = 2.0;

% =====================================================
% MATLAB CODER
% =====================================================

cfg = coder.config('lib');
cfg.TargetLang = 'C++';
cfg.GenerateReport = true;

codegen('mpcController', ...
    '-config', cfg, ...
    '-args', { ...
        x_current, ...
        refHorizon, ...
        u_last_applied, ...
        params}, ...
    '-c', ...
    '-report');
