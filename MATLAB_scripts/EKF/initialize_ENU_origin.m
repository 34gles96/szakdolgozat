function [p_ecef0, T_enu_ecef] = initialize_ENU_origin(lla0)
%#codegen

phi    = lla0(1);
lambda = lla0(2);
h      = lla0(3);


% Constant values during transformation from LLA to ECEF

a = 6378137.0;

f = 1.0 / 298.257223563;   % Earth flattening

e2 = f * (2.0 - f);

N = a / sqrt( ...
    1.0 - e2 * sin(phi)^2 );   % prime vertical radius


% Transform initial position from LLA to ECEF

X_0 = (N + h) * cos(phi) * cos(lambda);

Y_0 = (N + h) * cos(phi) * sin(lambda);

Z_0 = (N * (1.0 - e2) + h) * sin(phi);


% Initial ECEF position = origin of ENU frame

p_ecef0 = [ ...
    X_0;
    Y_0;
    Z_0 ];


% Construct rotation transformation from ECEF to ENU

sinLam = sin(lambda);
cosLam = cos(lambda);

sinPhi = sin(phi);
cosPhi = cos(phi);


R_enu_ecef = [ ...
    -sinLam,             cosLam,            0.0;
    -sinPhi*cosLam,     -sinPhi*sinLam,     cosPhi;
     cosPhi*cosLam,      cosPhi*sinLam,      sinPhi ];


% Homogeneous transformation:
%
% p_enu =
% R_enu_ecef * p_ecef
% - R_enu_ecef * p_ecef0
%
% therefore:
%
% t = -R * p_ecef0

t_enu_ecef = ...
    -R_enu_ecef * p_ecef0;


% Construct fixed homogeneous ECEF -> ENU transformation

T_enu_ecef = zeros(4,4);

T_enu_ecef(1:3,1:3) = R_enu_ecef;

T_enu_ecef(1:3,4) = t_enu_ecef;

T_enu_ecef(4,4) = 1.0;


end