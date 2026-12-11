function q_prior = predict_quaternion_body2ENU( ...
    q_previous, omega_imu, gyro_bias, dt)
%#codegen
%
% Predict Body -> ENU quaternion using IMU angular velocity.
%
% Inputs:
%   q_previous = [qw; qx; qy; qz]
%                previous posterior quaternion q_(k-1)^+
%
%   omega_imu  = [wx; wy; wz]
%                gyro measurement in BODY frame [rad/s]
%
%   gyro_bias  = [bgx; bgy; bgz]
%                estimated gyro bias [rad/s]
%
%   dt         = sampling time [s]
%
% Output:
%   q_prior    = predicted quaternion q_k^-
%                describing Body -> ENU orientation

    %% 1. Remove estimated gyro bias
    omega = omega_imu - gyro_bias;

    %% 2. Magnitude of angular velocity
    omega_norm = sqrt( ...
        omega(1)^2 + ...
        omega(2)^2 + ...
        omega(3)^2 );

    %% 3. Calculate incremental quaternion delta_q

    if omega_norm > 1e-8

        % Rotation angle during dt
        theta = omega_norm * dt;

        % Rotation axis
        ux = omega(1) / omega_norm;
        uy = omega(2) / omega_norm;
        uz = omega(3) / omega_norm;

        half_theta = theta / 2.0;

        delta_q = [ ...
            cos(half_theta);
            ux * sin(half_theta);
            uy * sin(half_theta);
            uz * sin(half_theta) ];

    else

        % Practically no rotation
        delta_q = [1.0; 0.0; 0.0; 0.0];

    end


    %% 4. Quaternion multiplication
    %
    % q_prior = q_previous (*) delta_q
    %
    % This order is used because:
    % q_previous : Body_(k-1) -> ENU
    % delta_q    : Body_k -> Body_(k-1)
    %
    % Therefore:
    %
    % Body_k -> Body_(k-1) -> ENU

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


    %% 5. Normalize quaternion

    q_norm = sqrt( ...
        q_prior(1)^2 + ...
        q_prior(2)^2 + ...
        q_prior(3)^2 + ...
        q_prior(4)^2 );

    q_prior = q_prior / q_norm;

end