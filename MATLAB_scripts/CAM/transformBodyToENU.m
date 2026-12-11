
function p_enu = transformBodyToENU(p_body, p_cog_enu, q)
%#codegen
%
% Transform a 3D point from Body/CoG frame into ENU.
%
% Inputs:
% p_body    [3x1] 3D trajectory point in Body frame [m]
% p_cog_enu [3x1] EKF-estimated CoG position in ENU [m]
% q         [4x1] Body -> ENU quaternion
%                  [qw; qx; qy; qz]
%
% Output:
% p_enu     [3x1] 3D trajectory point in ENU [m]
%
% Body frame:
%   X = forward, Y = left, Z = up
%
% ENU frame:
%   X = East, Y = North, Z = Up

% Normalize quaternion
q = q / norm(q);

qw = q(1);
qx = q(2);
qy = q(3);
qz = q(4);

% Body -> ENU rotation matrix
R_enu_body = [ ...
    1-2*(qy^2+qz^2), 2*(qx*qy-qw*qz), 2*(qx*qz+qw*qy);
    2*(qx*qy+qw*qz), 1-2*(qx^2+qz^2), 2*(qy*qz-qw*qx);
    2*(qx*qz-qw*qy), 2*(qy*qz+qw*qx), 1-2*(qx^2+qy^2)
];

% Rotate body point into ENU and add CoG translation
p_enu = R_enu_body * p_body + p_cog_enu;

end
