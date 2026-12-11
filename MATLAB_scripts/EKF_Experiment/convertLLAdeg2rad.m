function lla_rad = convertLLAdeg2rad(lla_deg)
%#codegen
%
% Input:
%   lla_deg = [latitude_deg;
%              longitude_deg;
%              altitude_m]
%
% Output:
%   lla_rad = [latitude_rad;
%              longitude_rad;
%              altitude_m]

lla_rad = lla_deg;

lla_rad(1) = lla_deg(1) * pi / 180.0;
lla_rad(2) = lla_deg(2) * pi / 180.0;

% altitude remains in meters
lla_rad(3) = lla_deg(3);

end