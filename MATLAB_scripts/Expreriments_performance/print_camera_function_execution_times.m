%% Plot Perception Execution Time Breakdown & Camera-EKF Synchronization (Thesis-Ready)
clear; clc; close all;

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
set(groot, 'DefaultLegendFontSize', 11);

%% 1. LOAD DATA
T = readtable('camera_pipeline_execution_and_sync.csv');
t_rel = T.ros_time_s - T.ros_time_s(1); % Relative time [s]

%% 2. FIGURE 1: STACKED EXECUTION TIME BREAKDOWN PER FRAME
figure('Name', 'Perception Callback Execution Breakdown', ...
       'Position', [100, 100, 1150, 580]);

stage_cols = {'stereo_sync_polyfit_ms', 'debug_pub_ms', 'pc_conv_ms', ...
              'traj_gen_ms', 'bev_gen_ms', 'img_conv_ms', 'lane_depth_ms', ...
              'white_pixel_ms', 'road_detect_ms', 'cam_to_enu_ms'};
stage_labels = {'Stereo + Polyfit (SGBM)', 'Debug Image Pub', 'Point-Cloud Conv', ...
                'Trajectory Gen', 'BEV Gen', 'Image Conv', 'Lane Depth', ...
                'White Pixel', 'Road Detect', 'Cam-to-ENU'};

Y_stages = fillmissing(T{:, stage_cols}, 'constant', 0);
b = bar(T.frame_id, Y_stages, 'stacked', 'BarWidth', 0.72);
colormap(turbo(numel(stage_cols)));

hold on;
plot(T.frame_id, T.total_callback_ms, 'ko-', ...
     'LineWidth', 1.6, 'MarkerSize', 5, 'MarkerFaceColor', 'k');
yline(100, '--r', '10 Hz Budget (100 ms)', ...
      'LineWidth', 1.4, 'FontName', 'Times New Roman', ...
      'FontSize', 12, 'FontWeight', 'bold', ...
      'LabelHorizontalAlignment', 'left');
hold off;

grid on;
grid minor;
xlim([min(T.frame_id) - 1, max(T.frame_id) + 1]);
ylim([0, max([max(T.total_callback_ms), 100]) * 1.15]);

xlabel('Frame ID', 'FontSize', 14, 'FontWeight', 'bold');
ylabel('Execution Time [ms]', 'FontSize', 14, 'FontWeight', 'bold');
title('Perception Callback Execution Time Breakdown per Frame', ...
      'FontSize', 15, 'FontWeight', 'bold');

legend([stage_labels, {'Total Callback'}], ...
       'Location', 'eastoutside', 'FontSize', 11);

%% 3. FIGURE 2: CAMERA-EKF SYNCHRONIZATION & IMAGE LATENCY
figure('Name', 'Camera-EKF Synchronization & Image Latency', ...
       'Position', [140, 140, 1150, 560]);

yyaxis left
valid_sync = ~isnan(T.cam_ekf_diff_ms);
stem(T.frame_id(valid_sync), T.cam_ekf_diff_ms(valid_sync), 'filled', ...
     'LineWidth', 1.6, 'MarkerSize', 6);
ylabel('Camera - Closest EKF [ms]', 'FontSize', 14, 'FontWeight', 'bold');
ylim([-12, 12]);
yline(0, ':k', 'LineWidth', 1.2);

yyaxis right
plot(T.frame_id, T.img_age_entry_ms, 's--', ...
     'LineWidth', 1.5, 'MarkerSize', 6, 'MarkerFaceColor', 'auto');
hold on;
valid_pub = ~isnan(T.img_age_pub_ms);
plot(T.frame_id(valid_pub), T.img_age_pub_ms(valid_pub), 'd-', ...
     'LineWidth', 1.7, 'MarkerSize', 6, 'MarkerFaceColor', 'auto');
hold off;
ylabel('Simulation Image Age [ms]', 'FontSize', 14, 'FontWeight', 'bold');
ylim([0, max([T.img_age_entry_ms; T.img_age_pub_ms], [], 'omitnan') * 1.15]);

grid on;
grid minor;
xlim([min(T.frame_id) - 1, max(T.frame_id) + 1]);

xlabel('Frame ID', 'FontSize', 14, 'FontWeight', 'bold');
title('Camera–EKF Synchronization & End-to-End Image Latency', ...
      'FontSize', 15, 'FontWeight', 'bold');

legend({'Cam - EKF Timestamp Diff', 'Image Age at Callback Entry', 'Image Age at ENU Publish'}, ...
       'Location', 'eastoutside', 'FontSize', 11);