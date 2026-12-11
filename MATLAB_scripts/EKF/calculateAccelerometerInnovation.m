function [innovation_acc, ...
          valid, ...
          acc_pred_body, ...
          a_long, ...
          a_lat, ...
          a_dyn] = ...
    calculateAccelerometerInnovation( ...
        acc_measured_body, ...
        q_prior, ...
        velocity, ...
        prev_velocity, ...
        steering_angle, ...
        wheelbase, ...
        dt)
%#codegen
%
% Calculates gravity-based accelerometer innovation.
%
% All acceleration vectors used for the innovation are
% expressed in BODY coordinates.
%
% Assumption:
%
% Vehicle dynamic acceleration is sufficiently small so that
% the accelerometer measurement is dominated by gravity.


%% =========================================================
% CONSTANTS
% =========================================================

g = 9.81;                  % [m/s^2]

a_dyn_max = ...
    0.5;                   % [m/s^2]

gravity_norm_threshold = ...
    0.5;                   % [m/s^2]


%% =========================================================
% DEFAULT OUTPUTS
% =========================================================

innovation_acc = ...
    zeros(3,1);

acc_pred_body = ...
    zeros(3,1);

a_long = ...
    0.0;

a_lat = ...
    0.0;

a_dyn = ...
    0.0;

valid = ...
    false;


%% =========================================================
% BASIC CHECKS
% =========================================================

if dt <= 0.0
    return;
end

if wheelbase <= 0.0
    return;
end


%% =========================================================
% 1. LONGITUDINAL ACCELERATION
%
%                 v(k) - v(k-1)
% a_long = -----------------------------
%                       dt
% =========================================================

a_long = ...
    (velocity - prev_velocity) / dt;


%% =========================================================
% 2. LATERAL ACCELERATION FROM BICYCLE MODEL
%
% yaw_rate =
%
%           v
%          --- tan(delta)
%           L
%
% and:
%
% a_lat = v * yaw_rate
%
% therefore:
%
%             v^2
% a_lat = ----------- tan(delta)
%              L
% =========================================================

a_lat = ...
    (velocity * velocity / wheelbase) ...
    * tan(steering_angle);


%% =========================================================
% 3. ESTIMATED DYNAMIC HORIZONTAL ACCELERATION
% =========================================================

a_dyn = ...
    sqrt( ...
        a_long * a_long ...
        + a_lat * a_lat);


%% =========================================================
% 4. FIRST LOW-DYNAMICS CONDITION
% =========================================================

if a_dyn >= a_dyn_max
    return;
end


%% =========================================================
% 5. ACCELEROMETER MAGNITUDE CHECK
%
% norm([ax ay az]') should be close to g
% if gravity dominates.
% =========================================================

acc_norm = ...
    norm(acc_measured_body);


gravity_norm_error = ...
    abs(acc_norm - g);


if gravity_norm_error >= gravity_norm_threshold
    return;
end


%% =========================================================
% 6. NORMALIZE A PRIORI QUATERNION
%
% q describes BODY -> ENU
% =========================================================

q = ...
    q_prior / norm(q_prior);


qw = q(1);
qx = q(2);
qy = q(3);
qz = q(4);


%% =========================================================
% 7. BODY -> ENU ROTATION MATRIX
% =========================================================

R_EB = [ ...

    1.0 - 2.0*(qy*qy + qz*qz), ...
    2.0*(qx*qy - qw*qz), ...
    2.0*(qx*qz + qw*qy);

    2.0*(qx*qy + qw*qz), ...
    1.0 - 2.0*(qx*qx + qz*qz), ...
    2.0*(qy*qz - qw*qx);

    2.0*(qx*qz - qw*qy), ...
    2.0*(qy*qz + qw*qx), ...
    1.0 - 2.0*(qx*qx + qy*qy)
];


%% =========================================================
% 8. ENU -> BODY ROTATION
% =========================================================

R_BE = ...
    R_EB.';


%% =========================================================
% 9. GRAVITY-RELATED SPECIFIC FORCE IN ENU
%
% Actual gravitational acceleration is:
%
%     [0]
% g = [0]
%     [-g]
%
% A stationary accelerometer measures opposite gravity:
%
%     [0]
%     [0]
%     [+g]
% =========================================================

acc_gravity_enu = [ ...
    0.0;
    0.0;
    -g
];


%% =========================================================
% 10. PREDICT ACCELEROMETER MEASUREMENT IN BODY FRAME
% =========================================================

acc_pred_body = ...
    R_BE * acc_gravity_enu;


%% =========================================================
% 11. INNOVATION
%
% measured - predicted
%
% BOTH are in BODY coordinates.
% =========================================================

innovation_acc = ...
    acc_measured_body ...
    - acc_pred_body;


%% =========================================================
% MEASUREMENT IS ACCEPTED
% =========================================================

valid = ...
    true;

end