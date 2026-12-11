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

%% ============================================================
% 1. INPUT FILES
%% ============================================================

scriptDir = fileparts(mfilename('fullpath'));

logDir = fullfile(scriptDir, "logs");

baselinePath = fullfile(logDir, "gnss_lla.csv"); % noisy gnss measurements

ekfPath    = fullfile(logDir, "ekf_state.csv"); % for SIMULATED(replayed) STATES, USE: "ekf_matlab_state.csv"
basePath   = fullfile(logDir, "truth_gps_base_front.csv");
roverPath  = fullfile(logDir, "truth_gps_rover_front.csv");
originPath = fullfile(logDir, "ENU0.txt");

% Base-to-rover baseline in the vehicle body frame
baselineBody = [0; 0.8; 0];

% Angle relative to vehicle forward X axis
beta = atan2(baselineBody(2), baselineBody(1));

% Maximum tested time shift in milliseconds
maxLagMs = 400;


%% ============================================================
% 2. READ CSV FILES
%% ============================================================

ekf = readtable(ekfPath);
base = readtable(basePath);
rover = readtable(roverPath);
gnssBaseline = readtable(baselinePath);

if ~isfinite(beta)
    error("Set baselineAngleBodyDeg before running.");
end

% Read ENU0.txt:
% timestamp_ms,X0_ecef_m,Y0_ecef_m,Z0_ecef_m

originData = readmatrix(originPath, ...
    "FileType", "text", ...
    "Delimiter", ",", ...
    "NumHeaderLines", 1);

originCandidates = originData(:,2:4);

originRadii = sqrt(sum(originCandidates.^2,2));

originIndex = find( ...
    all(isfinite(originCandidates),2) & ...
    originRadii > 6e6 & originRadii < 7e6, ...
    1, "first");

if isempty(originIndex)
    error("No valid ECEF origin in ENU0.txt.");
end

originECEF = originCandidates(originIndex,:).';

fprintf("ENU origin: %.6f %.6f %.6f m\n", originECEF);

%% ============================================================
%   YAW FROM MEASURED GNSS DATAS
%% ============================================================

antenna1ENU = gnssToENU( ...
    gnssBaseline.lat1, ...
    gnssBaseline.lon1, ...
    gnssBaseline.alt1, ...
    originECEF);

antenna2ENU = gnssToENU( ...
    gnssBaseline.lat2, ...
    gnssBaseline.lon2, ...
    gnssBaseline.alt2, ...
    originECEF);

% Baseline: antenna 1 -> antenna 2
bGnssENU = antenna2ENU - antenna1ENU;

bGnssE = bGnssENU(:,1);
bGnssN = bGnssENU(:,2);

% Heading of the measured baseline in ENU
yawBaselineGnss = atan2(bGnssN, bGnssE);

% Convert baseline direction into vehicle heading
yawGnssBaseline = yawBaselineGnss - beta;

% Wrap to [-pi, pi]
yawGnssBaseline = atan2( ...
    sin(yawGnssBaseline), ...
    cos(yawGnssBaseline));

% Reject invalid or very short baselines
baselineLengthGnss = hypot(bGnssE, bGnssN);
yawGnssBaseline(baselineLengthGnss < 0.10) = NaN;


%% ============================================================
% 3. PREPARE EKF STATE
%% ============================================================

% Ignore the zero-quaternion initialization rows.

qNorm = sqrt( ...
    ekf.qw.^2 + ekf.qx.^2 + ...
    ekf.qy.^2 + ekf.qz.^2);

valid = ...
    qNorm > 0.5 & ...
    isfinite(ekf.timestamp_ms) & ...
    isfinite(ekf.E) & isfinite(ekf.N);

ekf = sortrows(ekf(valid,:), "timestamp_ms");

[~, idx] = unique(ekf.timestamp_ms, "stable");
ekf = ekf(idx,:);

% Time is in milliseconds
tEKF = ekf.timestamp_ms;

% EKF positions in ENU
Eekf = ekf.E;
Nekf = ekf.N;


%% ============================================================
% 4. EKF YAW FROM QUATERNION
%% ============================================================

% Quaternion is assumed to be body -> ENU.
% Stored order: [qw, qx, qy, qz].

q = [ekf.qw, ekf.qx, ekf.qy, ekf.qz];
q = q ./ vecnorm(q, 2, 2);

qw = q(:,1);
qx = q(:,2);
qy = q(:,3);
qz = q(:,4);

yawEKF = atan2( ...
    2.*(qw.*qz + qx.*qy), ...
    1 - 2.*(qy.^2 + qz.^2));

yawEKF = unwrap(yawEKF);


%% ============================================================
% 5. CONVERT REAL GNSS DATA TO ENU
%% ============================================================

% Sort by timestamp and remove duplicate timestamps.

base = sortrows(base, "timestamp_ms");
rover = sortrows(rover, "timestamp_ms");

[~, idx] = unique(base.timestamp_ms, "stable");
base = base(idx,:);

[~, idx] = unique(rover.timestamp_ms, "stable");
rover = rover(idx,:);

tTruth = base.timestamp_ms;

% Coordinates in the same ENU frame as the EKF
baseENU = gnssToENU( ...
    base.latitude, ...
    base.longitude, ...
    base.altitude, ...
    originECEF);

roverENU = gnssToENU( ...
    rover.latitude, ...
    rover.longitude, ...
    rover.altitude, ...
    originECEF);

Etrue = baseENU(:,1);
Ntrue = baseENU(:,2);


%% ============================================================
% 6. TRUE HEADING FROM DUAL-GNSS BASELINE
%% ============================================================

% The two GNSS receivers may have different timestamps.
% Interpolate rover measurements onto base timestamps.

Erover = interp1( ...
    rover.timestamp_ms, roverENU(:,1), ...
    tTruth, "linear", NaN);

Nrover = interp1( ...
    rover.timestamp_ms, roverENU(:,2), ...
    tTruth, "linear", NaN);

% Baseline vector: Rover - Base
bE = Erover - Etrue;
bN = Nrover - Ntrue;

% Baseline yaw relative to East
yawBaseline = atan2(bN, bE);

% Correct for antenna orientation in the body frame
% True vehicle yaw relative to ENU East
yawTrue = atan2( ...
    sin(yawBaseline - beta), ...
    cos(yawBaseline - beta));

% Exclude degenerate baseline measurements
yawTrue(hypot(bE,bN) < 0.10) = NaN;


%% ============================================================
% DIAGNOSTIC: TRUE GNSS BASELINE
%% ============================================================

timeSec = (tTruth - tTruth(1)) / 1000;

% Horizontal GNSS baseline length
baselineLength = hypot(bE, bN);

fprintf("\nGROUND-TRUTH BASELINE\n");

fprintf("Mean baseline length: %.4f m\n", ...
    mean(baselineLength, "omitnan"));

fprintf("Baseline std: %.4f m\n", ...
    std(baselineLength, "omitnan"));

figure("Name", "GNSS Baseline Verification", "Position", [100 100 850 450]);

plot(timeSec, baselineLength, ...
    "k-", "LineWidth", 1.5);

hold on;

% Expected horizontal baseline from mounting geometry
yline(0.8, "k--", "Expected baseline (0.8 m)", ...
    "FontSize", 12, "FontName", "Times New Roman", "LabelHorizontalAlignment", "left");

grid on;
grid minor;

xlabel("Elapsed time [s]", "FontSize", 14, "FontWeight", "bold");
ylabel("Baseline length [m]", "FontSize", 14, "FontWeight", "bold");
title("Ground-Truth GNSS Baseline Length", "FontSize", 15, "FontWeight", "bold");


%% ============================================================
% 7. SELECT MATCHING TIMESTAMPS
%% ============================================================

% Keep only ground-truth samples for which every possible
% shift in [-maxLagMs, +maxLagMs] stays inside EKF data.

common = ...
    tTruth >= tEKF(1) + maxLagMs & ...
    tTruth <= tEKF(end) - maxLagMs;

% Use moving samples to identify a position lag.
% Convert milliseconds to seconds before differentiation.

vE = gradient(Etrue, tTruth/1000);
vN = gradient(Ntrue, tTruth/1000);

speed = hypot(vE,vN);

moving = speed >= 0.3;

validPos = common & moving & ...
    isfinite(Etrue) & isfinite(Ntrue);

if nnz(validPos) < 3
    error("Not enough overlapping moving samples.");
end

% Reference data for optimization
t = tTruth(validPos);

Eref = Etrue(validPos);
Nref = Ntrue(validPos);


%% ============================================================
% 8. DIAGNOSTIC: TRUE YAW AND NOISY-GNSS-BASELINE-YAW COMPARISON
%% ============================================================

tGnss = gnssBaseline.timestamp_ms;

% Sort timestamps
[tGnss, sortIdx] = sort(tGnss);
yawGnssBaseline = yawGnssBaseline(sortIdx);

% Remove duplicate timestamps
[~, uniqueIdx] = unique(tGnss, "stable");

tGnss = tGnss(uniqueIdx);
yawGnssBaseline = yawGnssBaseline(uniqueIdx);

% Interpolate ground-truth heading at the new CSV timestamps
yawTrueAtGnss = interp1( ...
    tTruth, ...
    unwrap(yawTrue), ...
    tGnss, ...
    "linear", ...
    NaN);

% Valid samples
validHeading = ...
    isfinite(yawTrueAtGnss) & ...
    isfinite(yawGnssBaseline);

% Circular heading error
headingError = atan2( ...
    sin(yawGnssBaseline(validHeading) - yawTrueAtGnss(validHeading)), ...
    cos(yawGnssBaseline(validHeading) - yawTrueAtGnss(validHeading)));

% Statistics
headingRMSE = rad2deg(sqrt(mean(headingError.^2)));

meanHeadingError = atan2( ...
    mean(sin(headingError)), ...
    mean(cos(headingError)));

meanHeadingErrorDeg = rad2deg(meanHeadingError);

fprintf("\n========== GNSS BASELINE vs GROUND TRUTH ==========\n");
fprintf("Valid samples:       %d\n", sum(validHeading));
fprintf("Heading RMSE:        %.4f deg\n", headingRMSE);
fprintf("Mean heading error:  %.4f deg\n", meanHeadingErrorDeg);
fprintf("Maximum abs error:   %.4f deg\n", ...
    rad2deg(max(abs(headingError))));
fprintf("==================================================\n");

idxValid = find(validHeading);

% Absolute heading errors in degrees
absErrorDeg = abs(rad2deg(headingError));
[~, maxIdx] = max(absErrorDeg);
originalIdx = idxValid(maxIdx);

fprintf("\nWORST HEADING SAMPLE\n");
fprintf("Timestamp:      %.0f ms\n", tGnss(originalIdx));
fprintf("GNSS heading:   %.3f deg\n", ...
    rad2deg(yawGnssBaseline(originalIdx)));
fprintf("True heading:   %.3f deg\n", ...
    rad2deg(yawTrueAtGnss(originalIdx)));
fprintf("Error:          %.3f deg\n", ...
    rad2deg(headingError(maxIdx)));
fprintf("Baseline:       %.4f m\n", baselineLengthGnss(originalIdx));


%% ============================================================
% 8. DEFINE COST FUNCTION USING ANONYMOUS FUNCTION
%% ============================================================

% J(tau) = mean squared horizontal position error
% EKF(t + tau) compared to Truth(t)

J = @(tau) mean( ...
    (interp1(tEKF, Eekf, t + tau, "linear") - Eref).^2 + ...
    (interp1(tEKF, Nekf, t + tau, "linear") - Nref).^2 ...
);


%% ============================================================
% 9. FIND OPTIMAL TIME SHIFT WITH FMINCON
%% ============================================================

tau0 = 0;                    % Initial guess
lb = -maxLagMs;              % Lower bound
ub =  maxLagMs;              % Upper bound

options = optimoptions("fmincon", ...
    "Algorithm", "sqp", ...
    "Display", "off");

[tauOptimal, Jmin] = fmincon( ...
    J, ...                   % Cost function
    tau0, ...                % Initial guess
    [], [], ...              % No linear inequality constraints
    [], [], ...              % No linear equality constraints
    lb, ub, ...              % Time-shift bounds
    [], ...                  % No nonlinear constraints
    options);


%% ============================================================
% 10. CALCULATE POSITION RMSE
%% ============================================================

% Position errors without any time shift
E0 = interp1(tEKF, Eekf, t, "linear");
N0 = interp1(tEKF, Nekf, t, "linear");

errorE0 = E0 - Eref;
errorN0 = N0 - Nref;

RMSE_E = sqrt(mean(errorE0.^2));
RMSE_N = sqrt(mean(errorN0.^2));

RMSE_2D = sqrt(J(0));

% Position errors with optimized time shift
Eshift = interp1( ...
    tEKF, Eekf, t + tauOptimal, "linear");

Nshift = interp1( ...
    tEKF, Nekf, t + tauOptimal, "linear");

errorEshift = Eshift - Eref;
errorNshift = Nshift - Nref;

RMSE_2D_shifted = sqrt(Jmin);


%% ============================================================
% 11. CALCULATE HEADING RMSE
%% ============================================================

validYaw = common & isfinite(yawTrue);

if nnz(validYaw) >= 3

    tyaw = tTruth(validYaw);
    yawRef = yawTrue(validYaw);

    % EKF heading without shifting
    yaw0 = interp1( ...
        tEKF, yawEKF, tyaw, "linear");

    % EKF heading shifted by optimal POSITION lag
    yawShift = interp1( ...
        tEKF, yawEKF, tyaw + tauOptimal, "linear");

    % Wrap heading errors into [-pi, pi]
    eYaw0 = atan2( ...
        sin(yaw0 - yawRef), ...
        cos(yaw0 - yawRef));

    eYawShift = atan2( ...
        sin(yawShift - yawRef), ...
        cos(yawShift - yawRef));

    RMSE_yaw = rad2deg(sqrt(mean(eYaw0.^2)));

    RMSE_yaw_shifted = ...
        rad2deg(sqrt(mean(eYawShift.^2)));

else

    RMSE_yaw = NaN;
    RMSE_yaw_shifted = NaN;

end


%% ============================================================
% ANALYZE HEADING BIAS
%% ============================================================

meanYawError = atan2( ...
    mean(sin(eYaw0)), ...
    mean(cos(eYaw0)));

yawResidual = atan2( ...
    sin(eYaw0 - meanYawError), ...
    cos(eYaw0 - meanYawError));

RMSE_yaw_withoutBias = ...
    rad2deg(sqrt(mean(yawResidual.^2)));

fprintf("\nHEADING BIAS ANALYSIS\n");

fprintf("Mean heading bias: %.4f deg\n", ...
    rad2deg(meanYawError));

fprintf("Original yaw RMSE: %.4f deg\n", RMSE_yaw);

fprintf("Bias-removed yaw RMSE: %.4f deg\n", ...
    RMSE_yaw_withoutBias);


%% ============================================================
% 12. PRINT RESULTS
%% ============================================================

fprintf("\n========== EKF EVALUATION ==========\n");

fprintf("East RMSE:      %.5f m\n", RMSE_E);
fprintf("North RMSE:     %.5f m\n", RMSE_N);
fprintf("2D RMSE:        %.5f m\n", RMSE_2D);

fprintf("\nTime-shift optimization:\n");

fprintf("Optimal tau:    %+.3f ms\n", tauOptimal);
fprintf("Original RMSE:  %.5f m\n", RMSE_2D);
fprintf("Shifted RMSE:   %.5f m\n", RMSE_2D_shifted);

fprintf("\nDual-GNSS heading:\n");

fprintf("Yaw RMSE:       %.5f deg\n", RMSE_yaw);
fprintf("Shifted yaw:    %.5f deg\n", RMSE_yaw_shifted);

fprintf("====================================\n");


%% ============================================================
% 13. VISUALIZE COST FUNCTION (COMMENTED OUT)
%% ============================================================
% tauValues = linspace(-maxLagMs, maxLagMs, 161);
% costValues = arrayfun(J, tauValues);
% 
% figure("Name", "Time Shift Optimization", "Position", [100 100 850 450]);
% plot(tauValues, sqrt(costValues), "k-", "LineWidth", 1.5);
% hold on;
% plot(tauOptimal, RMSE_2D_shifted, "ko", "MarkerFaceColor", "k");
% grid on;
% grid minor;
% xlabel("Time shift \tau [ms]", "FontSize", 14, "FontWeight", "bold");
% ylabel("Horizontal RMSE [m]", "FontSize", 14, "FontWeight", "bold");
% title("Cost Function Minimization", "FontSize", 15, "FontWeight", "bold");


%% ============================================================
% 14. PLOT POSITION TRAJECTORIES
%% ============================================================

figure("Name", "EKF Trajectory", "Position", [120 120 850 650]);

plot(Eref, Nref, "k-", "LineWidth", 1.8);
hold on;

plot(E0, N0, "b--", "LineWidth", 1.4);

plot(Eshift, Nshift, "r:", "LineWidth", 1.8);

axis equal;
grid on;
grid minor;

xlabel("East [m]", "FontSize", 14, "FontWeight", "bold");
ylabel("North [m]", "FontSize", 14, "FontWeight", "bold");
title("Position Trajectory Comparison (ENU)", "FontSize", 15, "FontWeight", "bold");

legend("Ground truth", "EKF", "Shifted EKF", "Location", "best");


%% ============================================================
% HORIZONTAL POSITION ERROR OVER TIME
%% ============================================================

timeSec = (t - t(1)) / 1000;

error2D = sqrt(errorE0.^2 + errorN0.^2);
error2D_shifted = sqrt(errorEshift.^2 + errorNshift.^2);


%% ============================================================
% MAXIMUM POSITION AND HEADING ERRORS
%% ============================================================

[maxPosError, idxMaxPos] = max(error2D, [], "omitnan");
[maxPosErrorShifted, idxMaxPosShifted] = max(error2D_shifted, [], "omitnan");
[maxYawError, idxMaxYaw] = max(abs(rad2deg(eYaw0)), [], "omitnan");
[maxYawErrorNoBias, idxMaxYawNoBias] = max(abs(rad2deg(yawResidual)), [], "omitnan");
[maxYawErrorShifted, idxMaxYawShifted] = max(abs(rad2deg(eYawShift)), [], "omitnan");

fprintf("\n========== MAXIMUM ERRORS ==========\n");

timeYaw = (tyaw - tyaw(1)) / 1000;

fprintf("\nPOSITION:\n");
fprintf("Maximum 2D error:         %.5f m\n", maxPosError);
fprintf("Time of maximum error:    %.3f s\n", timeSec(idxMaxPos));
fprintf("Maximum shifted error:    %.5f m\n", maxPosErrorShifted);
fprintf("Time of maximum shifted:  %.3f s\n", timeSec(idxMaxPosShifted));

fprintf("\nHEADING:\n");
fprintf("Maximum heading error:    %.4f deg\n", maxYawError);
fprintf("Time of maximum error:    %.3f s\n", timeYaw(idxMaxYaw));
fprintf("Maximum bias-removed:     %.4f deg\n", maxYawErrorNoBias);
fprintf("Maximum shifted heading:  %.4f deg\n", maxYawErrorShifted);
fprintf("====================================\n");


figure("Name", "Position Error", "Position", [140 140 850 450]);

plot(timeSec, error2D, "k-", "LineWidth", 1.5);
hold on;
plot(timeSec, error2D_shifted, "b--", "LineWidth", 1.5);

grid on;
grid minor;

xlabel("Elapsed time [s]", "FontSize", 14, "FontWeight", "bold");
ylabel("Horizontal position error [m]", "FontSize", 14, "FontWeight", "bold");
title("EKF Horizontal Position Error vs. Time", "FontSize", 15, "FontWeight", "bold");

legend( ...
    sprintf("Original EKF (RMSE = %.3f m)", RMSE_2D), ...
    sprintf("Time-shifted EKF (RMSE = %.3f m)", RMSE_2D_shifted), ...
    "Location", "best");


%% ============================================================
% HEADING ERROR ANALYSIS
%% ============================================================

timeYaw = (tyaw - tyaw(1)) / 1000;
yawErrorDeg = rad2deg(eYaw0);
yawErrorWithoutBias = rad2deg(atan2( ...
    sin(eYaw0 - meanYawError), ...
    cos(eYaw0 - meanYawError)));

figure("Name", "Heading Error Analysis", "Position", [160 160 850 450]);

plot(timeYaw, yawErrorDeg, "k-", "LineWidth", 1.5);
hold on;
plot(timeYaw, yawErrorWithoutBias, "b--", "LineWidth", 1.5);
yline(0, "r:", "LineWidth", 1.2);

grid on;
grid minor;

xlabel("Elapsed time [s]", "FontSize", 14, "FontWeight", "bold");
ylabel("Heading error [deg]", "FontSize", 14, "FontWeight", "bold");
title("EKF Heading Error vs. Time", "FontSize", 15, "FontWeight", "bold");

legend( ...
    sprintf("Original heading error (RMSE = %.2f deg)", RMSE_yaw), ...
    sprintf("Bias-removed heading error (RMSE = %.2f deg)", RMSE_yaw_withoutBias), ...
    "Zero error", ...
    "Location", "best");


%% ============================================================
% 15. SAVE NUMERICAL RESULTS
%% ============================================================

result = table( ...
    t, Eref, Nref, ...
    E0, N0, ...
    Eshift, Nshift, ...
    errorE0, errorN0, ...
    errorEshift, errorNshift);

outputPath = fullfile( ...
    fileparts(ekfPath), "ekf_evaluation.csv");

writetable(result, outputPath);

fprintf("Saved results: %s\n", outputPath);


%% ============================================================
% 15. 3D BASELINE
%% ============================================================

Urover = interp1( ...
    rover.timestamp_ms, ...
    roverENU(:,3), ...
    tTruth, "linear", NaN);

bU = Urover - baseENU(:,3);

baselineLength3D = sqrt( ...
    bE.^2 + bN.^2 + bU.^2);

fprintf("\n3D BASELINE ANALYSIS\n");

fprintf("Mean 3D length: %.5f m\n", ...
    mean(baselineLength3D, "omitnan"));

fprintf("Maximum 3D length: %.5f m\n", ...
    max(baselineLength3D, [], "omitnan"));

fprintf("3D length standard deviation: %.5f m\n", ...
    std(baselineLength3D, "omitnan"));


%% ============================================================
% RAW HEADING COMPARISON
%% ============================================================

tTruth = tTruth(:);
timeTruthSec = (tTruth - tTruth(1)) / 1000;

yawEKF_atTruth = interp1( ...
    tEKF(:), ...
    yawEKF(:), ...
    tTruth, ...
    "linear", NaN);

yawEKF_deg = rad2deg(atan2( ...
    sin(yawEKF_atTruth), ...
    cos(yawEKF_atTruth)));

yawTrue_deg = rad2deg(atan2( ...
    sin(yawTrue(:)), ...
    cos(yawTrue(:))));

fprintf("Time samples: %d\n", numel(timeTruthSec));
fprintf("True yaw samples: %d\n", numel(yawTrue_deg));
fprintf("EKF yaw samples: %d\n", numel(yawEKF_deg));

figure("Name", "Raw Heading Comparison", "Position", [180 180 850 450]);

plot(timeTruthSec, yawTrue_deg, "k-", "LineWidth", 1.5);
hold on;
plot(timeTruthSec, yawEKF_deg, "b--", "LineWidth", 1.5);

grid on;
grid minor;

xlabel("Elapsed time [s]", "FontSize", 14, "FontWeight", "bold");
ylabel("Heading [deg]", "FontSize", 14, "FontWeight", "bold");
title("EKF Heading vs. Dual-GNSS Ground Truth", "FontSize", 15, "FontWeight", "bold");

legend( ...
    "Dual-GNSS ground truth", ...
    "EKF estimate", ...
    "Location", "best");


%% ============================================================
% DIAGNOSTIC: MEASURED POS - TRUE POS
%% ============================================================

antenna1ENU = gnssToENU( ...
    gnssBaseline.lat1, ...
    gnssBaseline.lon1, ...
    gnssBaseline.alt1, ...
    originECEF);

antenna2ENU = gnssToENU( ...
    gnssBaseline.lat2, ...
    gnssBaseline.lon2, ...
    gnssBaseline.alt2, ...
    originECEF);

tGnss = gnssBaseline.timestamp_ms;

baseENU_atGnss = interp1( ...
    tTruth, baseENU, tGnss, "linear", NaN);

roverENU_atGnss = interp1( ...
    tTruth, roverENU, tGnss, "linear", NaN);

errorAntenna1 = antenna1ENU - baseENU_atGnss;
errorAntenna2 = antenna2ENU - roverENU_atGnss;

error2D_Antenna1 = hypot(errorAntenna1(:,1), errorAntenna1(:,2));
error2D_Antenna2 = hypot(errorAntenna2(:,1), errorAntenna2(:,2));

error3D_Antenna1 = vecnorm(errorAntenna1, 2, 2);
error3D_Antenna2 = vecnorm(errorAntenna2, 2, 2);

validPosition = ...
    all(isfinite(errorAntenna1), 2) & ...
    all(isfinite(errorAntenna2), 2);

fprintf("\n========== DUAL-GNSS POSITION ERROR ==========\n");

fprintf("\nANTENNA 1:\n");
fprintf("2D RMSE: %.4f m\n", sqrt(mean(error2D_Antenna1(validPosition).^2)));
fprintf("3D RMSE: %.4f m\n", sqrt(mean(error3D_Antenna1(validPosition).^2)));
fprintf("Maximum 2D error: %.4f m\n", max(error2D_Antenna1(validPosition)));

fprintf("\nANTENNA 2:\n");
fprintf("2D RMSE: %.4f m\n", sqrt(mean(error2D_Antenna2(validPosition).^2)));
fprintf("3D RMSE: %.4f m\n", sqrt(mean(error3D_Antenna2(validPosition).^2)));
fprintf("Maximum 2D error: %.4f m\n", max(error2D_Antenna2(validPosition)));

fprintf("\n==============================================\n");


%% ============================================================
% 16. SAVE & PLOT MEASUREMENT INNOVATIONS PER ITERATION
%% ============================================================

% Sort and deduplicate GNSS measurement stream chronologically
gnssSorted = sortrows(gnssBaseline, "timestamp_ms");
[~, uniqueGnssIdx] = unique(gnssSorted.timestamp_ms, "stable");
gnssSorted = gnssSorted(uniqueGnssIdx, :);

tInnov = gnssSorted.timestamp_ms;
numMeas = numel(tInnov);

ant1SortedENU = gnssToENU( ...
    gnssSorted.lat1, gnssSorted.lon1, gnssSorted.alt1, originECEF);
ant2SortedENU = gnssToENU( ...
    gnssSorted.lat2, gnssSorted.lon2, gnssSorted.alt2, originECEF);

bSortedENU = ant2SortedENU - ant1SortedENU;
yawMeasSorted = atan2( ...
    sin(atan2(bSortedENU(:,2), bSortedENU(:,1)) - beta), ...
    cos(atan2(bSortedENU(:,2), bSortedENU(:,1)) - beta));
yawMeasSorted(hypot(bSortedENU(:,1), bSortedENU(:,2)) < 0.10) = NaN;

% Preallocate innovation logs for each measurement iteration k
innovE = NaN(numMeas, 1);
innovN = NaN(numMeas, 1);
innovYaw = NaN(numMeas, 1);

for k = 1:numMeas
    tk = tInnov(k);
    if tk >= tEKF(1) && tk <= tEKF(end)
        E_est = interp1(tEKF, Eekf, tk, "linear");
        N_est = interp1(tEKF, Nekf, tk, "linear");
        yaw_est = interp1(tEKF, yawEKF, tk, "linear");

        % Innovation y_k = z_k - h(x_hat_k)
        innovE(k) = ant1SortedENU(k, 1) - E_est;
        innovN(k) = ant1SortedENU(k, 2) - N_est;
        innovYaw(k) = atan2( ...
            sin(yawMeasSorted(k) - yaw_est), ...
            cos(yawMeasSorted(k) - yaw_est));
    end
end

innovYawDeg = rad2deg(innovYaw);

% Save iteration-by-iteration innovations to CSV
innovResult = table( ...
    tInnov, innovE, innovN, innovYawDeg, ...
    'VariableNames', {'timestamp_ms', 'innov_E_m', 'innov_N_m', 'innov_yaw_deg'});

innovOutputPath = fullfile(fileparts(ekfPath), "ekf_innovations.csv");
writetable(innovResult, innovOutputPath);
fprintf("Saved innovations: %s\n", innovOutputPath);

% Plot innovations in thesis style
timeInnovSec = (tInnov - tInnov(1)) / 1000;

figure("Name", "EKF Innovations", "Position", [200 200 850 600]);

subplot(2, 1, 1);
plot(timeInnovSec, innovE, "k-", "LineWidth", 1.5);
hold on;
plot(timeInnovSec, innovN, "b--", "LineWidth", 1.5);
yline(0, "r:", "LineWidth", 1.2);
grid on;
grid minor;
xlabel("Elapsed time [s]", "FontSize", 14, "FontWeight", "bold");
ylabel("Position innovation [m]", "FontSize", 14, "FontWeight", "bold");
title("EKF GNSS Position Innovations", "FontSize", 15, "FontWeight", "bold");
legend("East innovation", "North innovation", "Zero mean", "Location", "best");

subplot(2, 1, 2);
plot(timeInnovSec, innovYawDeg, "k-", "LineWidth", 1.5);
hold on;
yline(0, "r:", "LineWidth", 1.2);
grid on;
grid minor;
xlabel("Elapsed time [s]", "FontSize", 14, "FontWeight", "bold");
ylabel("Heading innovation [deg]", "FontSize", 14, "FontWeight", "bold");
title("EKF Dual-GNSS Heading Innovation", "FontSize", 15, "FontWeight", "bold");
legend("Yaw innovation", "Zero mean", "Location", "best");


%% ============================================================
% LOCAL FUNCTIONS
%% ============================================================

function enu = gnssToENU(latDeg, lonDeg, altM, originECEF)

    % WGS84 constants
    a = 6378137.0;
    f = 1/298.257223563;
    e2 = f*(2-f);

    lat = deg2rad(latDeg(:));
    lon = deg2rad(lonDeg(:));
    alt = altM(:);

    RN = a ./ sqrt(1-e2.*sin(lat).^2);

    X = (RN+alt).*cos(lat).*cos(lon);
    Y = (RN+alt).*cos(lat).*sin(lon);
    Z = (RN.*(1-e2)+alt).*sin(lat);

    xyz = [X,Y,Z];

    % ENU origin latitude and longitude from ECEF
    X0 = originECEF(1);
    Y0 = originECEF(2);
    Z0 = originECEF(3);

    b = a*(1-f);
    ep2 = (a^2-b^2)/b^2;

    p = hypot(X0,Y0);

    theta = atan2(Z0*a,p*b);

    lat0 = atan2( ...
        Z0+ep2*b*sin(theta)^3, ...
        p-e2*a*cos(theta)^3);

    lon0 = atan2(Y0,X0);

    % ECEF -> ENU rotation matrix
    R = [
        -sin(lon0), cos(lon0), 0;
        -sin(lat0)*cos(lon0), -sin(lat0)*sin(lon0), cos(lat0);
         cos(lat0)*cos(lon0),  cos(lat0)*sin(lon0), sin(lat0)
    ];

    % Relative position in ECEF
    dXYZ = xyz - originECEF(:).';

    % Rotate into ENU
    enu = (R*dXYZ.').';

end