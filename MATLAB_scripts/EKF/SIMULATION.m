clear;
clc;

% Reset persistent variables inside EKF_func
clear EKF_func;


%% ============================================================
% LOAD RECORDED EKF INPUT
% ============================================================

inputData = readtable( ...
    fullfile("logs", "ekf_input.csv"), ...
    "VariableNamingRule", "preserve");

N = height(inputData);

fprintf("Loaded %d EKF input samples.\n", N);


%% ============================================================
% INITIALIZE EKF STATE
% ============================================================

state = initializeEKFState();


%% ============================================================
% PREALLOCATE OUTPUT LOGS
% ============================================================

timestamp_ms = zeros(N,1);

p_log  = zeros(N,3);
q_log  = zeros(N,4);
bg_log = zeros(N,3);


%% ============================================================
% REPLAY ALL RECORDED EKF CALLS
% ============================================================

for k = 1:N

    %% --------------------------------------------------------
    % IMU INPUT
    % ---------------------------------------------------------

    IMU.valid = logical(inputData.imu_valid(k));

    IMU.timestamp = ...
        inputData.imu_timestamp_ms(k);

    IMU.gyro = [
        inputData.gyro_x(k);
        inputData.gyro_y(k);
        inputData.gyro_z(k)
    ];


    

    IMU.gyro_covariance = [
        inputData.gyro_cov_00(k), inputData.gyro_cov_01(k), inputData.gyro_cov_02(k);
        inputData.gyro_cov_10(k), inputData.gyro_cov_11(k), inputData.gyro_cov_12(k);
        inputData.gyro_cov_20(k), inputData.gyro_cov_21(k), inputData.gyro_cov_22(k)
    ];

    
    IMU.accel = [
    inputData.accel_x(k);
    inputData.accel_y(k);
    inputData.accel_z(k)
    ];


    IMU.accel_covariance = [
    inputData.accel_cov_00(k), inputData.accel_cov_01(k), inputData.accel_cov_02(k);
    inputData.accel_cov_10(k), inputData.accel_cov_11(k), inputData.accel_cov_12(k);
    inputData.accel_cov_20(k), inputData.accel_cov_21(k), inputData.accel_cov_22(k)
    ];



    %% --------------------------------------------------------
    % IMU MOUNTING
    % ---------------------------------------------------------

    IMU.mounting.x_sensor_body = [
        inputData.mount_x_x(k);
        inputData.mount_x_y(k);
        inputData.mount_x_z(k)
    ];

    IMU.mounting.y_sensor_body = [
        inputData.mount_y_x(k);
        inputData.mount_y_y(k);
        inputData.mount_y_z(k)
    ];

    IMU.mounting.z_sensor_body = [
        inputData.mount_z_x(k);
        inputData.mount_z_y(k);
        inputData.mount_z_z(k)
    ];


    %% --------------------------------------------------------
    % GNSS INPUT
    % ---------------------------------------------------------

    GNSS.valid = logical(inputData.gnss_valid(k));

    GNSS.timestamp = ...
        inputData.gnss_timestamp_ms(k);

    GNSS.lla1 = [
        inputData.lla1_lat(k);
        inputData.lla1_lon(k);
        inputData.lla1_alt(k)
    ];

    GNSS.lla2 = [
        inputData.lla2_lat(k);
        inputData.lla2_lon(k);
        inputData.lla2_alt(k)
    ];

    GNSS.hAcc1 = inputData.hAcc1(k);
    GNSS.vAcc1 = inputData.vAcc1(k);

    GNSS.hAcc2 = inputData.hAcc2(k);
    GNSS.vAcc2 = inputData.vAcc2(k);


    % These fields may be overwritten inside EKF_func
    GNSS.position1_enu = [
        inputData.position1_enu_x(k);
        inputData.position1_enu_y(k);
        inputData.position1_enu_z(k)
    ];

    GNSS.position2_enu = [
        inputData.position2_enu_x(k);
        inputData.position2_enu_y(k);
        inputData.position2_enu_z(k)
    ];

    GNSS.position_enu = [
        inputData.position_enu_x(k);
        inputData.position_enu_y(k);
        inputData.position_enu_z(k)
    ];

    GNSS.baseline_enu = [
        inputData.baseline_enu_x(k);
        inputData.baseline_enu_y(k);
        inputData.baseline_enu_z(k)
    ];

    GNSS.baseline_body = [
        inputData.baseline_body_x(k);
        inputData.baseline_body_y(k);
        inputData.baseline_body_z(k)
    ];


    %% --------------------------------------------------------
    % VEHICLE INPUT
    % ---------------------------------------------------------

    Vehicle.velocity = ...
        inputData.vehicle_velocity(k);

    Vehicle.steering_angle = ...
        inputData.vehicle_steering_angle(k);

    Vehicle.wheelbase = ...
        inputData.vehicle_wheelbase(k);


    %% --------------------------------------------------------
    % RUN EKF
    % ---------------------------------------------------------

    state = EKF_func( ...
        IMU, ...
        GNSS, ...
        Vehicle, ...
        state);


    %% --------------------------------------------------------
    % STORE EKF OUTPUT
    % ---------------------------------------------------------

    timestamp_ms(k) = IMU.timestamp;

    p_log(k,:)  = state.p.';
    q_log(k,:)  = state.q.';
    bg_log(k,:) = state.bg.';

end


%% ============================================================
% CREATE OUTPUT TABLE
% ============================================================

matlabResult = table( ...
    timestamp_ms, ...
    p_log(:,1), ...
    p_log(:,2), ...
    p_log(:,3), ...
    q_log(:,1), ...
    q_log(:,2), ...
    q_log(:,3), ...
    q_log(:,4), ...
    bg_log(:,1), ...
    bg_log(:,2), ...
    bg_log(:,3), ...
    'VariableNames', { ...
        'timestamp_ms', ...
        'E', ...
        'N', ...
        'U', ...
        'qw', ...
        'qx', ...
        'qy', ...
        'qz', ...
        'bgx', ...
        'bgy', ...
        'bgz'});


%% ============================================================
% SAVE MATLAB RESULT
% ============================================================

writetable( ...
    matlabResult, ...
    fullfile("logs", "ekf_matlab_state.csv"));


fprintf("EKF replay finished.\n");