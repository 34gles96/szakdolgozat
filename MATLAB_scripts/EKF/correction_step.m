function state = correction_step(GNSS, state)
%#codegen
%
% state:
%   p  : 3x1 ENU vehicle position
%   q  : 4x1 Body -> ENU quaternion [qw qx qy qz]'
%   bg : 3x1 gyro bias
%   P  : 10x10 a priori covariance
%
% GNSS:
%   position_enu  : 3x1 vehicle/body-reference position in ENU
%   position1_enu : 3x1 GNSS antenna 1 position in ENU
%   position2_enu : 3x1 GNSS antenna 2 position in ENU
%   baseline_body : known P1 -> P2 baseline in body frame
%
% Example for:
%
%       +x_B forward
%            ^
%            |
%   P2 o-----+-----o P1
%
% P1 = right antenna
% P2 = left antenna
%
% baseline_body = [0; B; 0]


%% =========================================================
% 1. SAVE A PRIORI STATE
% =========================================================

p_prior  = state.p;
q_prior  = state.q;
bg_prior = state.bg;
P_prior  = state.P;


%% =========================================================
% 2. NORMALIZE A PRIORI QUATERNION
% =========================================================

q_prior = q_prior / norm(q_prior);


%% =========================================================
% 3. POSITION INNOVATION
% =========================================================

innovation_position = ...
    GNSS.position_enu - p_prior;


%% =========================================================
% 4. DUAL-GNSS BASELINE INNOVATION
%
% measured:
%
%     b_meas = p2 - p1
%
% predicted:
%
%     b_pred = R_ENU_BODY(q_prior) * b_body
%
% innovation:
%
%     y_b = b_meas - b_pred
%
% Also calculate:
%
%     H_bq = d(b_pred)/dq
% =========================================================

[innovation_baseline, ...
 b_measured_enu, ...
 b_predicted_enu, ...
 H_bq] = ...
    dualGnssBaselineInnovation( ...
        GNSS.position1_enu, ...
        GNSS.position2_enu, ...
        GNSS.baseline_body, ...
        q_prior);

%% DEBUG
%{ 
disp("b_measured_enu:");
disp(b_measured_enu);

disp("b_predicted_enu:");
disp(b_predicted_enu);

disp("baseline norm measured:");
disp(norm(b_measured_enu));

disp("baseline norm predicted:");
disp(norm(b_predicted_enu));

disp("baseline_body:");
disp(GNSS.baseline_body);
%}

%% =========================================================
% 5. COMPLETE INNOVATION VECTOR
% =========================================================

innovation = [
    innovation_position;
    innovation_baseline
];


%% =========================================================
% 6. MEASUREMENT JACOBIAN
%
% State ordering:
%
% x = [ p(3)
%       q(4)
%       bg(3) ]
%
% total = 10 states
% =========================================================

H = zeros(6,10);


% ---------------------------------------------------------
% Position measurement
%
% h_p(x) = p
%
% therefore:
%
% dh_p / dp = I
% ---------------------------------------------------------

H(1:3,1:3) = eye(3);


% ---------------------------------------------------------
% Baseline measurement
%
% h_b(x) =
%
% R_ENU_BODY(q) * b_body
%
% Only depends on quaternion in this model
% ---------------------------------------------------------

H(4:6,4:7) = H_bq;


%% =========================================================
% 7. MEASUREMENT COVARIANCE
% =========================================================

R_position1 = diag([
    GNSS.hAcc1^2;
    GNSS.hAcc1^2;
    GNSS.vAcc1^2
]);

R_position2 = diag([
    GNSS.hAcc2^2;
    GNSS.hAcc2^2;
    GNSS.vAcc2^2
]);


% This covariance corresponds to measurement vector:
%
% z =
%
% [ p1
%   p2 - p1 ]
%
% assuming receiver errors are independent.

R_measurement = [
     R_position1,             -R_position1;
    -R_position1,  R_position1 + R_position2
];


%% =========================================================
% 8. INNOVATION COVARIANCE
% =========================================================

S = ...
    H * P_prior * H.' ...
    + R_measurement;


%% =========================================================
% 9. KALMAN GAIN
% =========================================================

K = ...
    P_prior * H.' / S;


%% =========================================================
% 10. STATE CORRECTION
% =========================================================


%% DEBUG
%{ 
disp("P_bq:");
disp(P_prior(8:10,4:7));

disp("K bias rows:");
disp(K(8:10,:));

disp("innovation:");
disp(innovation);
%}



delta_x = ...
    K * innovation;
%{  

disp("delta_bg:");
disp(delta_x(8:10));
%}

delta_p = ...
    delta_x(1:3);

delta_q = ...
    delta_x(4:7);

delta_bg = ...
    delta_x(8:10);


p_posterior = ...
    p_prior + delta_p;

q_posterior = ...
    q_prior + delta_q;

bg_posterior = ...
    bg_prior + delta_bg;


%% =========================================================
% 11. NORMALIZE QUATERNION
% =========================================================

q_posterior = ...
    q_posterior / norm(q_posterior);


%% =========================================================
% 12. JOSEPH-FORM COVARIANCE UPDATE
% =========================================================

I = eye(10);

P_posterior = ...
    (I - K*H) * P_prior * (I - K*H).' ...
    + K * R_measurement * K.';


% Optional numerical symmetry enforcement
P_posterior = ...
    0.5 * (P_posterior + P_posterior.');





%% DEBUG
%{ 
fprintf("||P_bq|| = %.12e\n", ...
    norm(P_prior(8:10,4:7), 'fro'));

fprintf("||K_bg|| = %.12e\n", ...
    norm(K(8:10,:), 'fro'));

fprintf("||innovation|| = %.12e\n", ...
    norm(innovation));

fprintf("delta_bg = [%+.12e %+.12e %+.12e]\n", ...
    delta_x(8), delta_x(9), delta_x(10));

%}

%% =========================================================
% 13. STORE POSTERIOR STATE
% =========================================================

state.p  = p_posterior;
state.q  = q_posterior;
state.bg = bg_posterior;
state.P  = P_posterior;

end