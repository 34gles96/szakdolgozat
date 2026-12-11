clear;
clc;
close all;

%% ============================================================
% GLOBAL FIGURE & PLOT STYLING (THESIS-READY)
%% ============================================================
set(groot, 'DefaultFigureColor', 'w');
set(groot, 'DefaultAxesFontName', 'Times New Roman');
set(groot, 'DefaultAxesFontSize', 13);
set(groot, 'DefaultAxesLineWidth', 1.1);
set(groot, 'DefaultAxesBox', 'on');
set(groot, 'DefaultAxesXGrid', 'on');
set(groot, 'DefaultAxesYGrid', 'on');
set(groot, 'DefaultAxesXMinorGrid', 'on');
set(groot, 'DefaultAxesYMinorGrid', 'on');
set(groot, 'DefaultAxesGridAlpha', 0.35);
set(groot, 'DefaultAxesMinorGridAlpha', 0.18);
set(groot, 'DefaultAxesGridColor', [0.2 0.2 0.2]);
set(groot, 'DefaultAxesMinorGridColor', [0.4 0.4 0.4]);
set(groot, 'DefaultTextFontName', 'Times New Roman');
set(groot, 'DefaultLegendFontSize', 12);


%% 1. READ THE CSV FILE
% ---------------------------------------------------------
% readtable() loads the CSV file into a MATLAB table.
%
% Each CSV column becomes a table variable:
%   iteration
%   Ts
%   E_current
%   N_current
%   yaw_current
%   v_current
%   ref0, ref1, ..., ref39
%   Q0, Q1, ..., Q15
%   ...
%
% Each CSV row represents one MPC invocation.
% ---------------------------------------------------------

csvFile = './Logs/mpc_replay.csv';

MPC_data = readtable(csvFile, ...
    'VariableNamingRule', 'preserve');


%% 2. SORT THE MPC INVOCATIONS
% ---------------------------------------------------------
% The iteration column defines the chronological order
% of the recorded MPC invocations.
%
% We use iteration because Ts is only a sampling duration,
% not an absolute timestamp.
%
% sortrows() sorts the rows of the table according to
% the selected column.
% ---------------------------------------------------------

MPC_data = sortrows(MPC_data, 'iteration');

% Number of recorded MPC invocations (number of CSV rows)
numIterations = height(MPC_data);

fprintf('Loaded %d MPC invocations.\n', numIterations);


%% 3. INITIALIZE THE REPLAY VARIABLES
% ---------------------------------------------------------
% Np = prediction horizon.
% Your MPC predicts 10 future control inputs.
%
% u_replay:
%   First optimal control input from every replayed MPC.
%   Dimensions: 2 x numIterations
%
% U_replay:
%   Complete optimal control sequence from every replayed MPC.
%   Dimensions: 2 x Np x numIterations
%
% u_cpp and U_cpp:
%   Original control outputs recorded by the C++ implementation.
%
% The first dimension represents:
%   Row 1: steering angle
%   Row 2: acceleration
% ---------------------------------------------------------

Np = 10;

u_replay = zeros(2, numIterations);
U_replay = zeros(2, Np, numIterations);

u_cpp = zeros(2, numIterations);
U_cpp = zeros(2, Np, numIterations);

% Differences between MATLAB replay and original C++ outputs
control_difference = zeros(2, numIterations);
sequence_difference = zeros(2, Np, numIterations);

% Predicted and reference positions for every MPC invocation
% Dimensions: 2 x Np x numIterations
%
% Row 1: East position
% Row 2: North position

predicted_position = zeros(2, Np, numIterations);
reference_position = zeros(2, Np, numIterations);

% Position error: predicted position - reference position
position_error = zeros(2, Np, numIterations);

% 2D position RMSE for each MPC invocation
position_rmse_per_iteration = zeros(1, numIterations);

% placeholder for current pos
current_position = zeros(2, numIterations);


%% 4. REPLAY EACH MPC INVOCATION
% ---------------------------------------------------------
% Each row of MPC_data contains all the information needed
% to reconstruct one MPC invocation.
%
% rowIdx is the current ROW INDEX in the MATLAB table.
%
% For example:
%   rowIdx = 1 -> reconstruct the first MPC invocation
%   rowIdx = 2 -> reconstruct the second MPC invocation
%   ...
%
% We reconstruct the original inputs and invoke the existing
% mpcController() function.
% ---------------------------------------------------------

for rowIdx = 1:numIterations

    fprintf('Replaying MPC iteration %d / %d\n', ...
        rowIdx, numIterations);


    %% 4.1. RECONSTRUCT THE CURRENT VEHICLE STATE
    % -----------------------------------------------------
    % The state vector contains:
    %
    % x_current =
    %   [East position;
    %    North position;
    %    Yaw angle;
    %    Vehicle velocity]
    %
    % MPC_data.E_current(rowIdx) accesses the value in the
    % E_current column and the current table row.
    % -----------------------------------------------------

    x_current = [
        MPC_data.E_current(rowIdx);
        MPC_data.N_current(rowIdx);
        MPC_data.yaw_current(rowIdx);
        MPC_data.v_current(rowIdx)
    ];

    % Store the initial vehicle position for this MPC invocation
    current_position(:, rowIdx) = x_current(1:2);


    %% 4.2. RECONSTRUCT THE PREVIOUS CONTROL INPUT
    % -----------------------------------------------------
    % The MPC uses the previously applied control input
    % when calculating the control-change penalty.
    %
    % u_last_applied =
    %   [Previous steering angle;
    %    Previous acceleration]
    % -----------------------------------------------------

    u_last_applied = [
        MPC_data.u_last_steering(rowIdx);
        MPC_data.u_last_acceleration(rowIdx)
    ];


    %% 4.3. READ THE SAMPLING TIME
    % -----------------------------------------------------
    % Ts is the sampling time recorded during the original
    % C++ MPC invocation.
    %
    % We use the original Ts for this replay invocation.
    % -----------------------------------------------------

    Ts = MPC_data.Ts(rowIdx);


    %% 4.4. RECONSTRUCT THE REFERENCE HORIZON
    % -----------------------------------------------------
    % The reference horizon is a 4 x Np matrix.
    %
    % Each column contains:
    %   [East position;
    %    North position;
    %    Yaw angle;
    %    Reference velocity]
    %
    % The CSV contains these 40 values in separate columns:
    %   ref0, ref1, ..., ref39
    %
    % First, we read them into a 40-element vector.
    % Then, reshape() converts this vector into a 4 x 10
    % matrix.
    % -----------------------------------------------------

    refVector = zeros(40, 1);

    for refIdx = 0:39

        % Generate the corresponding CSV column name
        columnName = sprintf('ref%d', refIdx);

        % Extract the numerical value from the current row
        % and the selected column
        refVector(refIdx + 1) = ...
            MPC_data{rowIdx, columnName};

    end

    % Convert the 40-element vector into a 4 x 10 matrix
    refHorizon = reshape(refVector, 4, Np);


    %% 4.5. RECONSTRUCT THE MPC PARAMETERS
    % -----------------------------------------------------
    % Reconstruct the parameter structure used by the
    % original mpcController() function.
    %
    % These parameters were recorded by the C++ logger.
    % -----------------------------------------------------

    params.Np = MPC_data.Np(rowIdx);

    params.Ts = Ts;

    params.L = MPC_data.L(rowIdx);

    params.deltaMax = MPC_data.deltaMax(rowIdx);

    params.aMin = MPC_data.aMin(rowIdx);

    params.aMax = MPC_data.aMax(rowIdx);

    % Store the initial state and sampling time
    x_current_history(:, rowIdx) = x_current;
    Ts_history(rowIdx) = params.Ts;


    %% 4.6. RECONSTRUCT THE Q MATRIX
    % -----------------------------------------------------
    % Q is the 4 x 4 state-error weighting matrix.
    %
    % Its 16 elements were stored in the CSV as:
    %   Q0, Q1, ..., Q15
    %
    % Read the values into a vector and reshape it.
    % -----------------------------------------------------

    Q_values = zeros(16, 1);

    for qIdx = 0:15

        columnName = sprintf('Q%d', qIdx);

        Q_values(qIdx + 1) = ...
            MPC_data{rowIdx, columnName};

    end

    params.Q = reshape(Q_values, 4, 4);


    %% 4.7. RECONSTRUCT THE R MATRIX
    % -----------------------------------------------------
    % R is the 2 x 2 control-input weighting matrix.
    %
    % Its elements were stored as:
    %   R0, R1, R2, R3
    % -----------------------------------------------------

    R_values = zeros(4, 1);

    for rIdx = 0:3

        columnName = sprintf('R%d', rIdx);

        R_values(rIdx + 1) = ...
            MPC_data{rowIdx, columnName};

    end

    params.R = reshape(R_values, 2, 2);


    %% 4.8. RECONSTRUCT THE S MATRIX
    % -----------------------------------------------------
    % S is the 2 x 2 control-change weighting matrix.
    %
    % Its elements were stored as:
    %   S0, S1, S2, S3
    % -----------------------------------------------------

    S_values = zeros(4, 1);

    for sIdx = 0:3

        columnName = sprintf('S%d', sIdx);

        S_values(sIdx + 1) = ...
            MPC_data{rowIdx, columnName};

    end

    params.S = reshape(S_values, 2, 2);


    %% 4.9. INVOKE THE EXISTING MATLAB MPC
    % -----------------------------------------------------
    % All the original MPC inputs have now been reconstructed.
    %
    % We invoke the existing mpcController() function with
    % exactly the same inputs that were recorded in C++.
    % -----------------------------------------------------

    [u_optimal_replay, U_optimal_replay] = mpcController( ...
        x_current, ...
        refHorizon, ...
        u_last_applied, ...
        params);


    %% 4.10. STORE THE MATLAB REPLAY RESULTS
    % -----------------------------------------------------
    % Store the outputs for the current MPC invocation.
    % -----------------------------------------------------

    u_replay(:, rowIdx) = u_optimal_replay;

    U_replay(:, :, rowIdx) = U_optimal_replay;


    %% 4.10.1. RECONSTRUCT THE PREDICTED VEHICLE HORIZON
    % -----------------------------------------------------
    % mpcController() returns the optimal control sequence,
    % but not the predicted vehicle states.
    %
    % Therefore, we reconstruct the predicted states by
    % propagating the vehicle model using the optimal controls.
    % -----------------------------------------------------

    % Initialize prediction with the current vehicle state
    x_predicted = x_current;

    for k = 1:Np

        % Extract optimal control at prediction step k
        % u = [steering angle; acceleration]
        u = U_optimal_replay(:, k);

        % Predict the next vehicle state using the existing
        % discrete bicycle model
        x_predicted = bicycleModelDiscrete( ...
            x_predicted, ...
            u, ...
            Ts, ...
            params.L);

        % Store predicted East and North positions
        predicted_position(:, k, rowIdx) = ...
            x_predicted(1:2);

        % Store corresponding reference East and North positions
        reference_position(:, k, rowIdx) = ...
            refHorizon(1:2, k);

        % Calculate position error
        position_error(:, k, rowIdx) = ...
            predicted_position(:, k, rowIdx) ...
            - reference_position(:, k, rowIdx);

    end

    % Calculate 2D position RMSE for this MPC invocation
    position_rmse_per_iteration(rowIdx) = sqrt( ...
        mean(sum(position_error(:, :, rowIdx).^2, 1)));


    %% 4.11. READ THE ORIGINAL C++ MPC OUTPUTS
    % -----------------------------------------------------
    % Read the control outputs that were recorded by the
    % C++ logger during the original MPC invocation.
    % -----------------------------------------------------

    % Original first control input
    u_cpp(:, rowIdx) = [
        MPC_data.steering_output(rowIdx);
        MPC_data.acceleration_output(rowIdx)
    ];


    %% 4.12. READ THE ORIGINAL FULL CONTROL SEQUENCE
    % -----------------------------------------------------
    % Reconstruct the original 2 x 10 control sequence.
    % -----------------------------------------------------

    for k = 1:Np

        steeringColumn = sprintf('U_steering_%d', k);

        accelerationColumn = sprintf('U_acceleration_%d', k);

        U_cpp(1, k, rowIdx) = ...
            MPC_data{rowIdx, steeringColumn};

        U_cpp(2, k, rowIdx) = ...
            MPC_data{rowIdx, accelerationColumn};

    end


    %% 4.13. CALCULATE THE DIFFERENCES
    % -----------------------------------------------------
    % Compare the MATLAB replay outputs with the original
    % C++ MPC outputs.
    % -----------------------------------------------------

    % Difference between the first control inputs
    control_difference(:, rowIdx) = ...
        u_replay(:, rowIdx) - u_cpp(:, rowIdx);

    % Difference between the complete control sequences
    sequence_difference(:, :, rowIdx) = ...
        U_replay(:, :, rowIdx) - U_cpp(:, :, rowIdx);

end


%% 5. CALCULATE REPLAY ERROR STATISTICS
% ---------------------------------------------------------
% Calculate the Root Mean Square Error (RMSE).
% ---------------------------------------------------------

firstControlRMSE = sqrt(mean(control_difference(:).^2));

sequenceRMSE = sqrt(mean(sequence_difference(:).^2));


%% 5. PLOT DESIRED AND PREDICTED TRAJECTORIES
% -----------------------------------------------------
% Compare the desired reference horizon with the
% predicted vehicle trajectory for three MPC invocations.
% -----------------------------------------------------

% Select three MPC invocations:
% first, middle and last
selectedIterations = unique(round(linspace( ...
    1, numIterations, 3)));

figure('Name', 'MPC Trajectory Comparison', 'Position', [100 100 1350 480]);

for plotIdx = 1:length(selectedIterations)

    % Selected MPC invocation
    iterationIdx = selectedIterations(plotIdx);

    subplot(1, 3, plotIdx);

    % Desired reference trajectory
    ref_E = reference_position(1, :, iterationIdx);
    ref_N = reference_position(2, :, iterationIdx);

    % Arc length of the desired reference horizon [m]
    ref_arc_length = sum(hypot(diff(ref_E), diff(ref_N)));

    % Predicted vehicle trajectory
    pred_E = predicted_position(1, :, iterationIdx);
    pred_N = predicted_position(2, :, iterationIdx);

    % Initial vehicle position
    initial_E = current_position(1, iterationIdx);
    initial_N = current_position(2, iterationIdx);

    % Plot desired trajectory
    plot(ref_E, ref_N, 'ko-', ...
        'LineWidth', 1.6, ...
        'MarkerSize', 5, ...
        'MarkerFaceColor', 'k');

    hold on;

    % Plot predicted trajectory
    plot(pred_E, pred_N, 'bx--', ...
        'LineWidth', 1.5, ...
        'MarkerSize', 7);

    % Plot initial vehicle position
    plot(initial_E, initial_N, 'rs', ...
        'MarkerSize', 8, ...
        'MarkerFaceColor', 'r');

    grid on;
    grid minor;
    axis equal;
    axis padded;

    xlabel('East position [m]', 'FontSize', 14, 'FontWeight', 'bold');
    ylabel('North position [m]', 'FontSize', 14, 'FontWeight', 'bold');

    title(sprintf('MPC invocation %d', iterationIdx), 'FontSize', 15, 'FontWeight', 'bold');
    subtitle(sprintf('Reference arc length: %.2f m', ref_arc_length), ...
        'FontName', 'Times New Roman', 'FontSize', 12);

    legend( ...
        sprintf('Desired reference (L = %.2f m)', ref_arc_length), ...
        'Predicted trajectory', ...
        'Initial vehicle position', ...
        'Location', 'best');

end

sgtitle('Desired vs. Predicted MPC Trajectories', ...
    'FontName', 'Times New Roman', 'FontSize', 16, 'FontWeight', 'bold');


%% 6. DISPLAY THE RESULTS
% ---------------------------------------------------------
% Print the replay comparison results in the MATLAB
% command window.
% ---------------------------------------------------------

fprintf('\n');
fprintf('========================================\n');
fprintf('           MPC REPLAY RESULTS           \n');
fprintf('========================================\n');

fprintf('MPC invocations:       %d\n', numIterations);

fprintf('First control RMSE:    %.12f\n', firstControlRMSE);

fprintf('Full sequence RMSE:    %.12f\n', sequenceRMSE);

fprintf('========================================\n');


%% 7. DIAGNOSE PREDICTION AND REFERENCE HORIZONS
% -----------------------------------------------------

fprintf('\n========== MPC HORIZON DIAGNOSTICS ==========\n');

for plotIdx = 1:length(selectedIterations)

    i = selectedIterations(plotIdx);

    % Initial vehicle state
    x0 = x_current_history(:, i);

    % Initial vehicle position
    p0 = x0(1:2);

    % Desired reference positions
    ref_first = reference_position(:, 1, i);
    ref_last  = reference_position(:, end, i);

    % Predicted positions
    pred_first = predicted_position(:, 1, i);
    pred_last  = predicted_position(:, end, i);

    % Sampling time and current velocity
    Ts_i = Ts_history(i);
    v_i  = x0(4);

    % Distances
    distance_to_first_reference = norm(ref_first - p0);

    distance_to_last_reference = norm(ref_last - p0);

    predicted_first_step = norm(pred_first - p0);

    predicted_total_displacement = norm(pred_last - p0);

    reference_horizon_length = norm(ref_last - ref_first);

    % Expected vehicle displacement if velocity stays constant
    expected_total_displacement = abs(v_i) * Np * Ts_i;

    expected_first_step = abs(v_i) * Ts_i;

    fprintf('\nMPC invocation: %d\n', i);

    fprintf('Ts:                         %.6f s\n', Ts_i);
    fprintf('Current velocity:           %.4f m/s\n', v_i);

    fprintf('Expected first step:        %.4f m\n', expected_first_step);
    fprintf('Actual predicted first:     %.4f m\n', predicted_first_step);

    fprintf('Expected total displacement: %.4f m\n', expected_total_displacement);

    fprintf('Predicted total displacement: %.4f m\n', predicted_total_displacement);

    fprintf('Distance to first reference: %.4f m\n', distance_to_first_reference);

    fprintf('Distance to last reference:  %.4f m\n', distance_to_last_reference);

    fprintf('Reference horizon length:    %.4f m\n', reference_horizon_length);

end

fprintf('\n=============================================\n');


%% 8. CALCULATE OVERALL POSITION RMSE
% -----------------------------------------------------
% Calculate the position RMSE over:
%   - Every MPC invocation
%   - Every prediction step
% -----------------------------------------------------

squared_position_error = sum(position_error.^2, 1);

positionRMSE_2D = sqrt( ...
    mean(squared_position_error(:)));

% Calculate RMSE separately for East and North
error_E = position_error(1, :, :);
error_N = position_error(2, :, :);

RMSE_E = sqrt(mean(error_E(:).^2));
RMSE_N = sqrt(mean(error_N(:).^2));

fprintf('\n========================================\n');
fprintf('       POSITION TRACKING RMSE           \n');
fprintf('========================================\n');

fprintf('East position RMSE:  %.6f m\n', RMSE_E);
fprintf('North position RMSE: %.6f m\n', RMSE_N);
fprintf('2D position RMSE:    %.6f m\n', positionRMSE_2D);

fprintf('========================================\n');


%% 9. PLOT POSITION RMSE PER MPC INVOCATION
% -----------------------------------------------------
% Shows how the prediction error changes over time.
% The horizontal axis represents the MPC invocation index.
% -----------------------------------------------------

figure('Name', 'MPC Horizon RMSE', 'Position', [120 120 850 450]);

plot(1:numIterations, ...
    position_rmse_per_iteration, ...
    'k-', 'LineWidth', 1.5);

grid on;
grid minor;

xlabel('MPC invocation [-]', 'FontSize', 14, 'FontWeight', 'bold');
ylabel('2D position RMSE [m]', 'FontSize', 14, 'FontWeight', 'bold');

title('MPC Predicted Horizon Position RMSE', 'FontSize', 15, 'FontWeight', 'bold');


%% 10. PLOT PREDICTED HORIZON VS REFERENCE HORIZON
% -----------------------------------------------------
% Select an MPC invocation to visualize.
%
% Both trajectories are plotted in ENU coordinates.
% -----------------------------------------------------

plotIteration = 1;

ref_E_single = reference_position(1, :, plotIteration);
ref_N_single = reference_position(2, :, plotIteration);
ref_arc_length_single = sum(hypot(diff(ref_E_single), diff(ref_N_single)));

figure('Name', 'Single MPC Horizon Comparison', 'Position', [140 140 850 650]);

% Reference trajectory
plot( ...
    ref_E_single, ...
    ref_N_single, ...
    'ko-', ...
    'LineWidth', 1.6, ...
    'MarkerSize', 5, ...
    'MarkerFaceColor', 'k');

hold on;

% Predicted trajectory
plot( ...
    predicted_position(1, :, plotIteration), ...
    predicted_position(2, :, plotIteration), ...
    'bx--', ...
    'LineWidth', 1.5, ...
    'MarkerSize', 7);

% Current vehicle position (matched to plotIteration)
plot( ...
    current_position(1, plotIteration), ...
    current_position(2, plotIteration), ...
    'rs', ...
    'MarkerSize', 8, ...
    'MarkerFaceColor', 'r');

grid on;
grid minor;
axis equal;
axis padded;

xlabel('East position [m]', 'FontSize', 14, 'FontWeight', 'bold');
ylabel('North position [m]', 'FontSize', 14, 'FontWeight', 'bold');

title(sprintf( ...
    'Predicted vs. Reference Horizon - MPC Invocation %d', ...
    plotIteration), 'FontSize', 15, 'FontWeight', 'bold');
subtitle(sprintf('Reference arc length: %.2f m', ref_arc_length_single), ...
    'FontName', 'Times New Roman', 'FontSize', 12);

legend( ...
    sprintf('Reference horizon (L = %.2f m)', ref_arc_length_single), ...
    'Predicted horizon', ...
    'Initial vehicle position', ...
    'Location', 'best');


%% 11. SAVE THE REPLAY RESULTS
% ---------------------------------------------------------
% Save the replayed outputs and comparison results.
% ---------------------------------------------------------
outputDirectory = './logsOUT/MPC';

if ~exist(outputDirectory, 'dir')
    mkdir(outputDirectory);
end

save(fullfile(outputDirectory, 'mpc_replay_results.mat'), ...
    'u_replay', 'U_replay', 'u_cpp', 'U_cpp', ...
    'control_difference', 'sequence_difference', ...
    'predicted_position', 'reference_position', ...
    'position_error', 'position_rmse_per_iteration');