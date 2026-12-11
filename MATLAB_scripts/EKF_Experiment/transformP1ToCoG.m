
function p_cog_enu = transformP1ToCoG(p_p1_enu, q, r_p1_body)
%#codegen
%
% Inputs:
% p_p1_enu  [3x1] GNSS P1 position in ENU [m]
% q         [4x1] Body-to-ENU quaternion [qw; qx; qy; qz]
% r_p1_body [3x1] CoG -> P1 mounting vector in body [m]
%
% Output:
% p_cog_enu [3x1] CoG position in ENU [m]

% Normalize quaternion
q = q / norm(q);

qw = q(1);
qx = q(2);
qy = q(3);
qz = q(4);

% Rotation matrix: Body -> ENU
R_enu_body = [ ...
    1-2*(qy^2+qz^2), 2*(qx*qy-qw*qz), 2*(qx*qz+qw*qy);
    2*(qx*qy+qw*qz), 1-2*(qx^2+qz^2), 2*(qy*qz-qw*qx);
    2*(qx*qz-qw*qy), 2*(qy*qz+qw*qx), 1-2*(qx^2+qy^2)
];

% Rotate mounting vector from body frame to ENU
r_p1_enu = R_enu_body * r_p1_body;

% Calculate CoG position in ENU
p_cog_enu = p_p1_enu - r_p1_enu;

end
