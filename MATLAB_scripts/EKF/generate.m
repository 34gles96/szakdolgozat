
clear;
clc;

%% =========================================================
% 1. MATLAB CODER CONFIGURATION
% ==========================================================

cfg = coder.config('lib');

% Generate C++
cfg.TargetLang = 'C++';

% Generate code generation report
cfg.GenerateReport = true;


%% =========================================================
% 2. IMU INPUT TYPE
% ==========================================================
%
% gyro:
%   3x1 angular velocity in SENSOR frame [rad/s]
%
% gyro_covariance:
%   3x3 gyroscope covariance [(rad/s)^2]
%
% accel:
%   3x1 acceleration in SENSOR frame [m/s^2]
%
% accel_covariance:
%   3x3 accelerometer covariance [(m/s^2)^2]
%
% Measurements are transformed SENSOR -> BODY
% inside EKF_func using the IMU mounting rotation.
% ==========================================================

mounting = struct( ...
    'x_sensor_body', zeros(3,1), ...
    'y_sensor_body', zeros(3,1), ...
    'z_sensor_body', zeros(3,1) ...
    );

IMU = struct( ...
    'valid',             false, ...
    'timestamp',         0.0, ...
    'gyro',              zeros(3,1), ...
    'gyro_covariance',   zeros(3,3), ...
    'accel',             zeros(3,1), ...
    'accel_covariance',  zeros(3,3), ...
    'mounting',          mounting ...
    );

IMU_type = coder.typeof(IMU);


%% =========================================================
% 3. GNSS INPUT TYPE
% ==========================================================
%
% Two GNSS receivers:
%
% lla1 = [latitude; longitude; altitude]
% lla2 = [latitude; longitude; altitude]
%
% Latitude and longitude are in radians.
% Altitude is in meters.
%
% ENU positions and baseline are calculated in EKF_func.
%
% timestamp: synchronized GNSS measurement time [ms]
% ==========================================================

GNSS = struct( ...
    'valid',          false, ...
    'timestamp',      0.0, ...
    'lla1',           zeros(3,1), ...
    'lla2',           zeros(3,1), ...
    'position1_enu',  zeros(3,1), ...
    'position2_enu',  zeros(3,1), ...
    'position_enu',   zeros(3,1), ...
    'baseline_enu',   zeros(3,1), ...
    'baseline_body',  zeros(3,1), ...
    'hAcc1',          0.0, ...
    'vAcc1',          0.0, ...
    'hAcc2',          0.0, ...
    'vAcc2',          0.0 ...
    );

GNSS_type = coder.typeof(GNSS);


%% =========================================================
% 4. VEHICLE INPUT TYPE
% ==========================================================
%
% velocity:
%   Longitudinal vehicle speed [m/s]
%
% steering_angle:
%   Steering angle [rad]
%
% wheelbase:
%   Distance between front and rear axles [m]
%
% r_p1_body: NEW
%   Fixed mounting vector from vehicle CoG to GNSS P1,
%   expressed in BODY coordinates [m].
%
% Body frame:
%   x = forward
%   y = left
%   z = up
%
% Used to calculate:
%
% p_CoG_ENU = p_P1_ENU - R_ENU_BODY * r_p1_body
% ==========================================================

Vehicle = struct( ...
    'velocity',       0.0, ...
    'steering_angle', 0.0, ...
    'wheelbase',      0.0, ...
    'r_p1_body',      zeros(3,1) ... % NEW
    );

Vehicle_type = coder.typeof(Vehicle);


%% =========================================================
% 5. EKF STATE TYPE
% ==========================================================
%
% Internal EKF state vector:
%
% x = [p; q; bg]
%
% p  : 3x1 GNSS P1 position in ENU [m]
% q  : 4x1 Body -> ENU quaternion [qw; qx; qy; qz]
% bg : 3x1 gyroscope bias [rad/s]
%
% Internal EKF state dimension = 10
%
% P : 10x10 state covariance
% Q : 10x10 process noise covariance
%
% p_ecef0:
%   Fixed ENU origin expressed in ECEF [m]
%
% Additional outputs:
%
% PosENU_cog: NEW
%   3x1 estimated CoG position in ENU [m]
%
%   PosENU_cog = p - R_ENU_BODY(q) * r_p1_body
%
% heading: NEW
%   Heading angle [rad], measured counterclockwise
%   from East toward North, in [-pi, pi].
%
%   heading = atan2( ...
%       2*(qw*qz + qx*qy), ...
%       1 - 2*(qy^2 + qz^2))
%
% IMPORTANT:
% PosENU_cog and heading are DERIVED OUTPUTS.
% They do not extend the internal 10-state EKF vector.
% ==========================================================

state = struct( ...
    'p',           zeros(3,1), ...
    'q',           zeros(4,1), ...
    'bg',          zeros(3,1), ...
    'P',           zeros(10,10), ...
    'Q',           zeros(10,10), ...
    'p_ecef0',     zeros(3,1), ...
    'PosENU_cog',  zeros(3,1), ... % NEW
    'heading',     0.0 ...        % NEW
    );

state_type = coder.typeof(state);


%% =========================================================
% 6. GENERATE STATIC C++ LIBRARY
% ==========================================================
%
% MATLAB entry point:
%
% state = EKF_func(IMU, GNSS, Vehicle, state)
%
% MATLAB Coder automatically detects helper functions,
% including:
%
% prediction_step.m
% correction_step.m
% accelerometer_correction_step.m
% transformP1ToCoG.m          NEW
% calculateHeading.m         NEW
%
% All helper functions must be on the MATLAB path.
% ==========================================================

codegen( ...
    '-config', cfg, ...
    '-o', 'vehicle_ekf', ...
    'EKF_func', ...
    '-args', { ...
        IMU_type, ...
        GNSS_type, ...
        Vehicle_type, ...
        state_type ...
    } ...
);


%% =========================================================
% 7. FINISHED
% ==========================================================

disp('==========================================');
disp('EKF C++ code generation finished.');
disp('Generated library: vehicle_ekf');
disp('New outputs: PosENU_cog, heading');
disp('==========================================');
