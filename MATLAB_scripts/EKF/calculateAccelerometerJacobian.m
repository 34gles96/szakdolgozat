function H_q = ...
    calculateAccelerometerJacobian(q_prior)
%#codegen
%
% Accelerometer measurement Jacobian with respect
% to quaternion only.
%
% Quaternion:
%
% q = [qw qx qy qz]'
%
% Predicted accelerometer:
%
% a_pred_body =
%
%     R_BE(q) * [0; 0; g]
%
%
% H_q dimension:
%
%     3 x 4
%
% because:
%
% 3 accelerometer measurements
% 4 quaternion state components


g = ...
    9.81;


%% =========================================================
% NORMALIZE QUATERNION
% =========================================================

q = ...
    q_prior / norm(q_prior);


qw = q(1);
qx = q(2);
qy = q(3);
qz = q(4);


%% =========================================================
% Predicted acceleration:
%
% ax = 2g(qx*qz - qw*qy)
%
% ay = 2g(qy*qz + qw*qx)
%
% az = g(1 - 2*qx^2 - 2*qy^2)
%
%
% H_q =
%
%      d[a_x a_y a_z]'
%      ----------------
%      d[qw qx qy qz]
% =========================================================

H_q = -g * [ ...

    -2.0*qy, ...
     2.0*qz, ...
    -2.0*qw, ...
     2.0*qx;

     2.0*qx, ...
     2.0*qw, ...
     2.0*qz, ...
     2.0*qy;

     0.0, ...
    -4.0*qx, ...
    -4.0*qy, ...
     0.0
];

end