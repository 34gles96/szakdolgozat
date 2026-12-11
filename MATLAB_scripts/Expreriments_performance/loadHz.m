%% Plot ROS 2 Topic Publishing Rates & Inter-Arrival Timing (Thesis-Ready)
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
set(groot, 'DefaultLegendFontSize', 12);

%% 1. LOAD CSV FILE
files = dir('topic_hz_20261206_185654.csv');
assert(~isempty(files), 'No topic_hz_*.csv files found in the current directory.');
[~, idx] = max([files.datenum]);
csvFile = files(idx).name;
fprintf('Loading: %s\n', csvFile);

T = readtable(csvFile, 'TextType', 'string');

% Remove any rows with NaN average rate
valid = ~isnan(T.average_rate_hz);
T = T(valid, :);

% Create short, clean topic labels for plotting
shortNames = regexprep(T.topic, '^.*/sensors/', 'sensors/');
shortNames = strrep(shortNames, '_', '\_'); % Escape underscores for MATLAB labels

% Compute inter-arrival period metrics in milliseconds
mean_period_ms = 1000 ./ T.average_rate_hz;
min_period_ms  = T.min_s * 1000;
max_period_ms  = T.max_s * 1000;
std_period_ms  = T.std_dev_s * 1000;

%% 2. PRINT SUMMARY TABLE TO COMMAND WINDOW
SummaryTable = table(T.topic, T.average_rate_hz, mean_period_ms, ...
                     min_period_ms, max_period_ms, std_period_ms, T.window, ...
                     'VariableNames', {'Topic', 'Rate_Hz', 'Mean_ms', ...
                                       'Min_ms', 'Max_ms', 'StdDev_ms', 'Samples'});
disp(SummaryTable);

%% 3. FIGURE 1: PUBLISHING FREQUENCY (Hz) — SEPARATE TALL WINDOW
figure('Name', 'ROS 2 Topic Publishing Rates', ...
       'Position', [100, 100, 950, 560]);

b = bar(T.average_rate_hz, 0.50, 'FaceColor', [0.18, 0.48, 0.78], 'LineWidth', 1.1);
set(gca, 'XTick', 1:height(T), 'XTickLabel', shortNames);
xtickangle(15); % Slight angle prevents long topic labels from colliding
ylabel('Publishing Rate [Hz]', 'FontSize', 14, 'FontWeight', 'bold');
title('ROS 2 Sensor & Vehicle Topic Publishing Rates', 'FontSize', 15, 'FontWeight', 'bold');

grid on;
grid minor;
ylim([0, max(T.average_rate_hz) * 1.18]);
xlim([0.4, height(T) + 0.6]);

% Add clear numeric Hz labels above each bar
for k = 1:height(T)
    text(k, T.average_rate_hz(k) + max(T.average_rate_hz)*0.02, ...
         sprintf('%.2f Hz', T.average_rate_hz(k)), ...
         'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom', ...
         'FontWeight', 'bold', 'FontSize', 12);
end

%% 4. FIGURE 2: INTER-ARRIVAL PERIOD & JITTER (ms) — SEPARATE TALL WINDOW
figure('Name', 'ROS 2 Message Inter-Arrival Jitter', ...
       'Position', [140, 140, 950, 580]);

x = 1:height(T);
hold on;

% Plot [Min, Max] range bars
for k = 1:height(T)
    plot([x(k), x(k)], [min_period_ms(k), max_period_ms(k)], '-', ...
         'Color', [0.55, 0.55, 0.55], 'LineWidth', 3.0);
end

% Plot Mean ± 1 Std Dev error bars
errorbar(x, mean_period_ms, std_period_ms, 'o', ...
         'Color', [0.85, 0.25, 0.15], 'MarkerFaceColor', [0.85, 0.25, 0.15], ...
         'MarkerSize', 7, 'LineWidth', 1.8, 'CapSize', 10);

% Plot Min and Max markers
plot(x, min_period_ms, 'v', 'MarkerEdgeColor', [0.12, 0.58, 0.28], ...
     'MarkerFaceColor', [0.12, 0.58, 0.28], 'MarkerSize', 7);
plot(x, max_period_ms, '^', 'MarkerEdgeColor', [0.15, 0.15, 0.15], ...
     'MarkerFaceColor', [0.15, 0.15, 0.15], 'MarkerSize', 7);

hold off;

set(gca, 'XTick', x, 'XTickLabel', shortNames);
xtickangle(15);
ylabel('Inter-Arrival Period [ms]', 'FontSize', 14, 'FontWeight', 'bold');
title('Message Inter-Arrival Period: Mean \pm 1 Std Dev and [Min, Max] Range', ...
      'FontSize', 15, 'FontWeight', 'bold');

legend({'[Min, Max] Span', 'Mean \pm Std Dev', 'Min Period', 'Max Period'}, ...
       'Location', 'northeast', 'FontSize', 12);

grid on;
grid minor;
xlim([0.4, height(T) + 0.6]);
ylim([0, max(max_period_ms) * 1.15]);