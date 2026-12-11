function state = EKF_func(IMU, GNSS, Vehicle, state)
%#codegen
%
% Main EKF function.
%
% state.p                  3x1 ENU position
% state.q                  4x1 Body -> ENU quaternion
% state.bg                 3x1 gyro bias
% state.P                  covariance matrix
%
% IMU.timestamp  IMU measurement timestamp [ms]
% GNSS.timestamp GNSS measurement timestamp [ms]
%
% prev_timestamp is persistent and stored in [ms].
% Time differences used by the prediction model are converted to [s].
% state.has_prev_imu_time  true after first IMU message


%% =========================================================
% 0. CONVERT EXTERNAL ROS GNSS INPUT
%
% ROS NavSatFix:
% latitude  -> degrees
% longitude -> degrees
%
% Inside the EKF all LLA angles are represented in radians.
% ==========================================================

GNSS.lla1 = convertLLAdeg2rad(GNSS.lla1);
GNSS.lla2 = convertLLAdeg2rad(GNSS.lla2);

%%


persistent prev_timestamp;
persistent T_enu_ecef; % hom trasnfromation matrix
persistent R_body_sensor;
persistent prev_velocity;
%% Debug

%{
fprintf( ...
    "EKF call: IMU.valid=%d  GNSS.valid=%d  IMU.t=%.3f  prev_t=%.3f\n", ...
    IMU.valid, ...
    GNSS.valid, ...
    IMU.timestamp, ...
    prev_timestamp);
%}

%% initialization
if isempty(prev_timestamp)
    prev_timestamp = -1;
end

if isempty(T_enu_ecef) % homogenius trasnfromation matrix
    T_enu_ecef = zeros(4,4);
end

if isempty(R_body_sensor) % rotation transfroamtion matrix
    R_body_sensor = zeros(3,3);
end

if isempty(prev_velocity)
    prev_velocity = 0.0;
end


% =========================================================
%  WAITING FOR FIRST VALID GNSS
% ==========================================================
% in the first gnss data transmission: init of ENU origin
% =========================================================
% INITIALIZE FIXED ENU FRAME, ORIENTATION AND COVARIANCE
% =========================================================
if prev_timestamp < 0

%disp(">>> INITIALIZATION BLOCK");

     if ~GNSS.valid
        return;
    end


  

    [p_ecef0, T_enu_ecef] = ...
        initialize_ENU_origin(GNSS.lla1);

    state.p_ecef0 = p_ecef0;


    % GNSS 1: LLA -> ECEF -> ENU
    p1_ecef = perform_LLA2ECEF(GNSS.lla1);

    p1_enu_h = ...
        T_enu_ecef * [p1_ecef; 1.0];

    p1_enu = p1_enu_h(1:3);


    % GNSS 2: LLA -> ECEF -> ENU
    p2_ecef = perform_LLA2ECEF(GNSS.lla2);

    p2_enu_h = ...
        T_enu_ecef * [p2_ecef; 1.0];

    p2_enu = p2_enu_h(1:3);


    % Baseline: right antenna -> left antenna
    baseline_enu = p2_enu - p1_enu;


    % Initial position
    state.p = p1_enu;


    % Initial orientation
    state.q = ...
        initializeOrientationFromGnssBaseline( ...
            p1_enu, p2_enu);


    % Initial covariance from GNSS
    [P_position, P_quaternion] = ...
        initializeCovarianceFromGnss( ...
            GNSS, ...
            baseline_enu, ...
            state.q);


    state.P(1:3, 1:3) = P_position;
    state.P(4:7, 4:7) = P_quaternion;


    % IMU sensor -> body rotation
    R_body_sensor = ...
        create_IMU2body_rotation( ...
            IMU.mounting.x_sensor_body, ...
            IMU.mounting.y_sensor_body, ...
            IMU.mounting.z_sensor_body);


    prev_timestamp = IMU.timestamp;
    prev_velocity = ...
        Vehicle.velocity;

    return;

end





%% =========================================================
% PREDICTION BY IMU GYROSCOPE + BICYCLE MODEL
% ==========================================================

if IMU.valid 

 %disp(">>> ABOUT TO CALL prediction_step");

    dt = (IMU.timestamp - prev_timestamp)/1000; %[sec]
    prev_timestamp = IMU.timestamp; %ms


    % IMU gives angular velocity in SENSOR frame
    omega_sensor = IMU.gyro;

    % Transform the same angular velocity into BODY frame
    omega_body = perform_IMUgyro2body( ...
        omega_sensor, ...
        R_body_sensor );

    % prediction_step expects gyro measurement in BODY frame
    IMU.gyro = omega_body;


    IMU.gyro_covariance = ...
        R_body_sensor * ...
        IMU.gyro_covariance * ...
        R_body_sensor.';


    accel_sensor = IMU.accel;

    accel_body = perform_IMUgyro2body( ...
        accel_sensor, ...
        R_body_sensor );

    IMU.accel = accel_body;


    IMU.accel_covariance = ...
        R_body_sensor * ...
        IMU.accel_covariance * ...
        R_body_sensor.';


    state = prediction_step( ...
        IMU, ...
        Vehicle, ...
        state, ...
        dt );



%% =====================================================
    % ACCELEROMETER GRAVITY CORRECTION
    %
    % Applied only if:
    %
    %   - longitudinal acceleration is small
    %   - lateral acceleration is small
    %   - |norm(accel) - g| is small
    %
    % This correction modifies ONLY:
    %
    %   state.q
    %   Pqq
    %   Pqb
    %   Pbq
    %
    % =====================================================

    [state, accel_correction_valid] = ...
        accelerometer_correction_step( ...
            IMU, ...
            Vehicle, ...
            state, ...
            prev_velocity, ...
            dt);


    %% -----------------------------------------------------
    % Store velocity for NEXT acceleration estimate
    %
    % IMPORTANT:
    % Do this after accelerometer correction because the
    % current correction needs v(k-1).
    % ------------------------------------------------------

    prev_velocity = ...
        Vehicle.velocity;

end


%% =========================================================
% GNSS CORRECTION
% ==========================================================

if GNSS.valid

    % GNSS antenna 1: LLA -> ECEF -> fixed ENU

    p1_ecef = ...
        perform_LLA2ECEF(GNSS.lla1);

    p1_enu_h = ...
        T_enu_ecef * [p1_ecef; 1.0];

    GNSS.position1_enu = ...
        p1_enu_h(1:3);


    % GNSS antenna 2: LLA -> ECEF -> fixed ENU

    p2_ecef = ...
        perform_LLA2ECEF(GNSS.lla2);

    p2_enu_h = ...
        T_enu_ecef * [p2_ecef; 1.0];

    GNSS.position2_enu = ...
        p2_enu_h(1:3);


    % Baseline measured directly in fixed ENU frame

    GNSS.baseline_enu = ...
        GNSS.position2_enu ...
        - GNSS.position1_enu;


    % Position used for absolute-position correction

    GNSS.position_enu = ...
        GNSS.position1_enu;


    % EKF correction

    state = correction_step( ...
        GNSS, ...
        state );


    

end

%% transfroming pos into COG-frame, determining heading (angle between
    %  E(ast) and COG forward-axis (x_B)) for MPC

    %state.PosENU_cog = transformP1ToCoG(state.p, state.q, Vehicle.r_p1_body);
    state.heading = calculateHeading(state.q);
    

end