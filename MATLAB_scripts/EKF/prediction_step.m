function state = prediction_step(IMU, Vehicle, state, dt)
%#codegen
%
% State:
%
% state.p  = [E; N; U]             3x1
% state.q  = [qw; qx; qy; qz]     4x1
% state.bg = gyro bias             3x1
% state.P  = covariance            10x10
% state.Q  = process noise         10x10
%
% Vehicle:
%
% Vehicle.velocity       = vehicle speed [m/s]
% Vehicle.steering_angle = steering angle [rad]
% Vehicle.wheelbase      = wheelbase [m]
%
% State ordering:
%
% x =
% [ position    1:3
%   quaternion  4:7
%   gyro bias   8:10 ]


%% =========================================================
% transfroming sensor frame measurements into body-frame


%DEBUG
%disp("prediction step is invoked");

%% =========================================================
% 1. SAVE PREVIOUS STATE
% ==========================================================

p_previous  = state.p;
q_previous  = state.q;
bg_previous = state.bg;


%% =========================================================
% 2. REMOVE ESTIMATED GYRO BIAS
% ==========================================================

omega = IMU.gyro - bg_previous; % best estimate for angular veolcity

wx = omega(1);
wy = omega(2);
wz = omega(3);


%% =========================================================
% 3. CALCULATE ROTATION DURING dt
% ==========================================================

omega_norm = sqrt( ...
    wx*wx + ...
    wy*wy + ...
    wz*wz );


if omega_norm > 1e-8

    % Total rotation angle during dt (during dt ang vel is supposed to be constant)
    theta = omega_norm * dt;

    % Rotation axis
    ux = wx / omega_norm;
    uy = wy / omega_norm;
    uz = wz / omega_norm;

    % Incremental quaternion : rotation of angle theta around u axis
    delta_q = [ ...
        cos(theta/2.0);
        ux * sin(theta/2.0);
        uy * sin(theta/2.0);
        uz * sin(theta/2.0) ];

else

    delta_q = [ ...
        1.0;
        0.0;
        0.0;
        0.0 ];

end


%% =========================================================
% 4. QUATERNION PREDICTION
%
% q_prior = q_previous (*) delta_q
% ==========================================================

w1 = q_previous(1);
x1 = q_previous(2);
y1 = q_previous(3);
z1 = q_previous(4);

w2 = delta_q(1);
x2 = delta_q(2);
y2 = delta_q(3);
z2 = delta_q(4);


q_prior = [ ...
    w1*w2 - x1*x2 - y1*y2 - z1*z2;
    w1*x2 + x1*w2 + y1*z2 - z1*y2;
    w1*y2 - x1*z2 + y1*w2 + z1*x2;
    w1*z2 + x1*y2 - y1*x2 + z1*w2 ];


%% =========================================================
% 5. NORMALIZE QUATERNION : bcs of numerical instability and valid rotation
% must satistfies  ||q|| = 1
% ==========================================================

q_norm = sqrt( ...
    q_prior(1)^2 + ...
    q_prior(2)^2 + ...
    q_prior(3)^2 + ...
    q_prior(4)^2 );

q_prior = q_prior / q_norm;


%% =========================================================
% 6. POSITION PREDICTION USING BICYCLE MODEL
% ==========================================================

v     = Vehicle.velocity;
delta = Vehicle.steering_angle;
L     = Vehicle.wheelbase;


%% ---------------------------------------------------------
% 6.1 Extract ENU yaw from previous quaternion
% ---------------------------------------------------------
%
% psi = atan2(R21, R11)
%
% where
%
% R21 = 2(qw*qz + qx*qy)
% R11 = 1 - 2(qy^2 + qz^2)

qw = q_previous(1);
qx = q_previous(2);
qy = q_previous(3);
qz = q_previous(4);


yaw_num = ...
    2.0 * (qw*qz + qx*qy);

yaw_den = ...
    1.0 - 2.0 * (qy*qy + qz*qz);


psi = atan2( ...
    yaw_num, ...
    yaw_den );


%% ---------------------------------------------------------
% 6.2 Bicycle-model yaw rate
% ---------------------------------------------------------
%
% psi_dot = v/L * tan(delta)

yaw_rate_bicycle = ...
    (v / L) * tan(delta);


%% ---------------------------------------------------------
% 6.3 Heading at middle of integration interval
% ---------------------------------------------------------
%
% psi_mid =
%
% psi + 1/2 * psi_dot * dt

psi_mid = ...
    psi ...
    + 0.5 * yaw_rate_bicycle * dt;


%% ---------------------------------------------------------
% 6.4 Predict ENU position
% ---------------------------------------------------------
%
% E_k = E_(k-1) + v*cos(psi_mid)*dt
%
% N_k = N_(k-1) + v*sin(psi_mid)*dt
%
% U_k = U_(k-1)

p_prior = p_previous;

p_prior(1) = ...
    p_previous(1) ...
    + v * cos(psi_mid) * dt;

p_prior(2) = ...
    p_previous(2) ...
    + v * sin(psi_mid) * dt;

p_prior(3) = ...
    p_previous(3);


%% =========================================================
% 7. GYRO BIAS PREDICTION
% ==========================================================
%
% Random-walk nominal model:
%
% bg_k^- = bg_(k-1)^+

bg_prior = bg_previous;


%% =========================================================
% 8. CREATE STATE TRANSITION JACOBIAN F
% ==========================================================

F = eye(10);


%% ---------------------------------------------------------
% 8.1 POSITION -> POSITION
% ---------------------------------------------------------
%
% p_k contains p_(k-1), therefore:
%
% dp_k / dp_(k-1) = I

F(1:3,1:3) = eye(3);


%% ---------------------------------------------------------
% 8.2 QUATERNION -> POSITION
% ---------------------------------------------------------
%
% Position depends on:
%
% psi = psi(q)
%
% Therefore:
%
% dp_k/dq =
%
% dp_k/dpsi * dpsi/dq


% psi = atan2(A, B)
%
% A = 2(qw*qz + qx*qy)
% B = 1 - 2(qy^2 + qz^2)

A = yaw_num;
B = yaw_den;

denominator = ...
    A*A + B*B;


% Derivatives of A with respect to quaternion
dA_dqw = 2.0*qz;
dA_dqx = 2.0*qy;
dA_dqy = 2.0*qx;
dA_dqz = 2.0*qw;


% Derivatives of B with respect to quaternion
dB_dqw = 0.0;
dB_dqx = 0.0;
dB_dqy = -4.0*qy;
dB_dqz = -4.0*qz;


% Derivative of atan2(A,B):
%
% dpsi/dq =
%
% (B*dA/dq - A*dB/dq)
% ---------------------
%       A^2 + B^2

dpsi_dqw = ...
    (B*dA_dqw - A*dB_dqw) / denominator;

dpsi_dqx = ...
    (B*dA_dqx - A*dB_dqx) / denominator;

dpsi_dqy = ...
    (B*dA_dqy - A*dB_dqy) / denominator;

dpsi_dqz = ...
    (B*dA_dqz - A*dB_dqz) / denominator;


dpsi_dq = [ ...
    dpsi_dqw, ...
    dpsi_dqx, ...
    dpsi_dqy, ...
    dpsi_dqz ];


% Position derivative with respect to yaw
%
% E = E_prev + v*cos(psi_mid)*dt
%
% N = N_prev + v*sin(psi_mid)*dt

dE_dpsi = ...
    -v * sin(psi_mid) * dt;

dN_dpsi = ...
     v * cos(psi_mid) * dt;


% Chain rule:
%
% dp/dq = dp/dpsi * dpsi/dq

F(1,4:7) = ...
    dE_dpsi * dpsi_dq;

F(2,4:7) = ...
    dN_dpsi * dpsi_dq;

F(3,4:7) = ...
    zeros(1,4);


%% ---------------------------------------------------------
% 8.3 QUATERNION -> QUATERNION
% ---------------------------------------------------------

Omega = [ ...
     0.0, -wx, -wy, -wz;
      wx, 0.0,  wz, -wy;
      wy, -wz, 0.0,  wx;
      wz,  wy, -wx, 0.0 ];


F_qq = ...
    eye(4) ...
    + 0.5 * Omega * dt;


F(4:7,4:7) = F_qq;


%% ---------------------------------------------------------
% 8.4 GYRO BIAS -> QUATERNION
% ---------------------------------------------------------

Xi = [ ...
    -qx, -qy, -qz;
     qw, -qz,  qy;
     qz,  qw, -qx;
    -qy,  qx,  qw ];


F_qb = ...
    -0.5 * Xi * dt;


F(4:7,8:10) = F_qb;




%% =========================================================
% 9. GYRO MEASUREMENT NOISE CONTRIBUTION
% ==========================================================

Q_gyro = calculateGyroProcessNoise( ...
    q_previous, ...
    IMU.gyro_covariance, ...
    dt );
%% =========================================================
% 10. COVARIANCE PREDICTION
% ==========================================================

P_prior = ...
    F * state.P * F.' ...
    + Q_gyro ...
    + state.Q;

%% =========================================================
% 11. SAVE A PRIORI STATE
% ==========================================================

state.p  = p_prior;
state.q  = q_prior;
state.bg = bg_prior;
state.P  = P_prior;

end