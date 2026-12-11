function p_ecef = perform_LLA2ECEF(lla)
%#codegen
%
% Converts geodetic LLA coordinates to ECEF.
%
% Input:
%   lla = [latitude;
%          longitude;
%          altitude]
%
%   latitude  [rad]
%   longitude [rad]
%   altitude  [m]
%
% Output:
%   p_ecef = [X;
%             Y;
%             Z]          [m]


%% =========================================================
% 1. EXTRACT LLA
% ==========================================================

phi    = lla(1);
lambda = lla(2);
h      = lla(3);


%% =========================================================
% 2. WGS-84 CONSTANTS
% ==========================================================

a = 6378137.0;

f = 1.0 / 298.257223563;

e2 = f * (2.0 - f);


%% =========================================================
% 3. PRIME VERTICAL RADIUS
% ==========================================================

sinPhi = sin(phi);
cosPhi = cos(phi);

sinLam = sin(lambda);
cosLam = cos(lambda);


N = ...
    a / sqrt( ...
        1.0 - e2 * sinPhi * sinPhi );


%% =========================================================
% 4. LLA -> ECEF
% ==========================================================

X = ...
    (N + h) ...
    * cosPhi ...
    * cosLam;


Y = ...
    (N + h) ...
    * cosPhi ...
    * sinLam;


Z = ...
    (N * (1.0 - e2) + h) ...
    * sinPhi;


%% =========================================================
% 5. OUTPUT VECTOR
% ==========================================================

p_ecef = [ ...
    X;
    Y;
    Z ];

end