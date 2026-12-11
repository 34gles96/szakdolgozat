function [P_position, P_quaternion] = ...
    initializeCovarianceFromGnss( ...
        GNSS, baseline_enu, q0)
%#codegen


% =========================================================
% POSITION COVARIANCE
% =========================================================

P_position = zeros(3,3);

P_position(1,1) = GNSS.hAcc1^2;
P_position(2,2) = GNSS.hAcc1^2;
P_position(3,3) = GNSS.vAcc1^2;


% =========================================================
% BASELINE COVARIANCE
% =========================================================

sigmaE2 = ...
    GNSS.hAcc1^2 + GNSS.hAcc2^2;

sigmaN2 = ...
    GNSS.hAcc1^2 + GNSS.hAcc2^2;

Sigma_baseline = [
    sigmaE2, 0.0;
    0.0,     sigmaN2
];


% =========================================================
% BASELINE -> YAW COVARIANCE
% =========================================================

bE = baseline_enu(1);
bN = baseline_enu(2);

r2 = bE^2 + bN^2;
%The Jacobian describes how sensitive yaw is to changes in the baseline components:
J_yaw = [
    -bN / r2, ...
     bE / r2
];

%he approximate yaw variance using first-order covariance propagation:
yaw_variance = ...
    J_yaw ...
    * Sigma_baseline ...
    * J_yaw.';


% =========================================================
% YAW -> QUATERNION COVARIANCE
% =========================================================


qw = q0(1);
qz = q0(4);

%For a rotation around the vertical axis only:
J_q = [
    -0.5 * qz;
     0.0;
     0.0;
     0.5 * qw
];


P_quaternion = ...
    J_q ...
    * yaw_variance ...
    * J_q.';

end