function Q_gyro = calculateGyroProcessNoise(q, Sigma_gyro, dt)
%#codegen
%
% Calculates the contribution of IMU gyroscope measurement noise
% to the EKF prediction covariance.
%
% q           : Body -> ENU quaternion [qw; qx; qy; qz]
% Sigma_gyro  : 3x3 gyro measurement covariance [(rad/s)^2]
% dt          : prediction timestep [s]
%
% Q_gyro      : 10x10 state process-noise contribution


qw = q(1);
qx = q(2);
qy = q(3);
qz = q(4);


%% Quaternion sensitivity to angular velocity

Xi = [ ...
    -qx, -qy, -qz;
     qw, -qz,  qy;
     qz,  qw, -qx;
    -qy,  qx,  qw ];


%% Noise-input Jacobian
%
% State ordering:
%
% x = [p(3); q(4); bg(3)]
%
% Gyro noise directly affects only the quaternion.

%deostn affecting another spatial state
G_gyro = zeros(10,3);

%noise-input Jacobian is
G_gyro(4:7,:) = ...
    0.5 * Xi * dt;


%% Gyroscope contribution to prediction covariance

Q_gyro = ...
    G_gyro ...
    * Sigma_gyro ...
    * G_gyro.';

end