
function [state, valid] = ...
    accelerometer_correction_step( ...
        IMU, ...
        Vehicle, ...
        state, ...
        prev_velocity, ...
        dt)
%#codegen
%
% Gravity-based accelerometer correction.
%
% IMPORTANT:
%
% This correction modifies:
%
%   state.q
%   state.bg
%
% It does NOT modify:
%
%   state.p
%
% Covariance is updated consistently using
% the Joseph form.
%
% Assumption:
% IMU.accel is expressed in BODY coordinates.
%
% State ordering:
%
% x =
% [
%   p(3)
%   q(4)
%   bg(3)
% ]


%% =========================================================
% 1. A PRIORI QUATERNION AND BIAS
% =========================================================

q_prior = state.q;
bg_prior = state.bg;

if ~isfinite(dt) || dt <= 0.0
    valid = false;
    return;
end

q_norm = norm(q_prior);

if ~isfinite(q_norm) || q_norm < 1e-12
    valid = false;
    return;
end

q_prior = q_prior / q_norm;


%% =========================================================
% 2. CALCULATE ACCELEROMETER INNOVATION
%
% Also performs low-dynamics validity check.
% =========================================================

[innovation_acc, ...
 valid, ...
 ~, ...
 ~, ...
 ~, ...
 ~] = ...
    calculateAccelerometerInnovation( ...
        IMU.accel, ...
        q_prior, ...
        Vehicle.velocity, ...
        prev_velocity, ...
        Vehicle.steering_angle, ...
        Vehicle.wheelbase, ...
        dt);


%% =========================================================
% 3. IF GRAVITY MODEL IS NOT VALID:
%    SKIP THIS CORRECTION
% =========================================================

if ~valid
    return;
end

if any(~isfinite(innovation_acc(:)))
    valid = false;
    return;
end


%% =========================================================
% 4. EXTRACT RELEVANT COVARIANCE BLOCKS
% =========================================================

P_prior = state.P;

P_qq_prior = ...
    P_prior(4:7,4:7);

P_bq_prior = ...
    P_prior(8:10,4:7);


%% =========================================================
% 5. ACCELEROMETER MEASUREMENT JACOBIAN
%
% H_q:
%
%      d(acc_pred_body)
%      ----------------
%             dq
%
% Dimension: 3x4
%
% Full H has dimension 3x10:
%
% H = [zeros(3,3), H_q, zeros(3,3)]
%
% Measurement prediction depends directly
% only on the quaternion.
% =========================================================

H_q = ...
    calculateAccelerometerJacobian( ...
        q_prior);

H = zeros(3,10);

H(:,4:7) = H_q;


%% =========================================================
% 6. ACCELEROMETER MEASUREMENT COVARIANCE
%
% If IMU.accel_covariance already contains VARIANCES,
% DO NOT square them again.
% =========================================================

R_acc = ...
    IMU.accel_covariance;


%% =========================================================
% 7. INNOVATION COVARIANCE
%
% S = Hq Pqq Hq' + Racc
%
% Dimension: 3x3
% =========================================================

S = ...
    H_q * P_qq_prior * H_q.' ...
    + R_acc;

if any(~isfinite(S(:)))
    valid = false;
    return;
end


%% =========================================================
% 8. KALMAN GAIN
%
% Quaternion gain:
%
% Kq = Pqq Hq' / S
%
% Dimension: 4x3
%
% Bias gain:
%
% Kb = Pbq Hq' / S
%
% Dimension: 3x3
%
% Position gain is deliberately zero.
% =========================================================

K_q = ...
    P_qq_prior * H_q.' / S;

K_b = ...
    P_bq_prior * H_q.' / S;


% Complete gain for the 10-state covariance update
K = zeros(10,3);

K(4:7,:) = K_q;
K(8:10,:) = K_b;


if any(~isfinite(K(:)))
    valid = false;
    return;
end


%% =========================================================
% 9. QUATERNION AND GYRO BIAS CORRECTION
% =========================================================

delta_q = ...
    K_q * innovation_acc;

delta_bg = ...
    K_b * innovation_acc;


q_posterior = ...
    q_prior + delta_q;

bg_posterior = ...
    bg_prior + delta_bg;


%% =========================================================
% 10. NORMALIZE QUATERNION
% =========================================================

q_norm = norm(q_posterior);

if ~isfinite(q_norm) || q_norm < 1e-12
    valid = false;
    return;
end

q_posterior = ...
    q_posterior / q_norm;


%% =========================================================
% 11. JOSEPH-FORM COVARIANCE UPDATE
%
% P+ = (I-KH) P- (I-KH)' + K R K'
%
% IMPORTANT:
%
% The position gain K(1:3,:) is zero.
%
% Therefore the position state is not corrected.
%
% However, covariance cross-blocks involving position
% are still updated to preserve consistency.
%
% This also updates:
%
%   Pqq
%   Pqb
%   Pbq
%   Pbb
% =========================================================

I = eye(10);

A = I - K * H;

P_posterior = ...
    A * P_prior * A.' ...
    + K * R_acc * K.';


% Optional numerical symmetry enforcement
P_posterior = ...
    0.5 * (P_posterior + P_posterior.');


if any(~isfinite(P_posterior(:)))
    valid = false;
    return;
end


%% =========================================================
% 12. STORE POSTERIOR STATE
% =========================================================

% Position is intentionally unchanged.

state.q = q_posterior;

state.bg = bg_posterior;

state.P = P_posterior;


end
