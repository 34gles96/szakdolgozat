function q0 = initializeOrientationFromGnssBaseline( ...
    p1_enu, p2_enu)
%#codegen

baseline_enu = p2_enu - p1_enu;

bE = baseline_enu(1);
bN = baseline_enu(2);

yaw = atan2(-bE, bN);

q0 = zeros(4,1);

q0(1) = cos(yaw / 2.0);
q0(2) = 0.0;
q0(3) = 0.0;
q0(4) = sin(yaw / 2.0);

end