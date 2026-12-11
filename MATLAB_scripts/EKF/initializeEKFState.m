function state = initializeEKFState()

    %% State placeholders
    state.p  = zeros(3,1);
    state.q  = zeros(4,1);
    state.bg = zeros(3,1);

    %% Covariance
    state.P = zeros(10,10);

    gyro_bias_std = [
        0.01;
        0.01;
        0.01
    ];

    state.P(8:10,8:10) = ...
        diag(gyro_bias_std.^2);

    %% Process noise
   state.Q = zeros(10,10);


% currently having cfg in C++ code:
%{
    bicycle_position_std = [
    0.01;
    0.01
    ];
%}

         state.Q = zeros(10,10);
        
        % Position process noise
        position_std = [0.01; 0.01; 0.01];
        
        % Quaternion process noise
        quaternion_std = [0.00; 0.00; 0.00; 0.00];
        
        % Gyroscope bias process noise
        gyro_bias_std = [0.000; 0.000; 0.000];
        
        % Construct diagonal covariance matrix
        Q_std = [
            position_std;
            quaternion_std;
            gyro_bias_std
        ];

        state.Q = diag(Q_std.^2);

    %% Placeholder
    state.p_ecef0 = zeros(3,1);

end