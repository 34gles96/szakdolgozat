
function psi = calculateHeading(q)
%#codegen
%
% Input:
% q   [4x1] Body-to-ENU quaternion [qw; qx; qy; qz]
%
% Output:
% psi [rad] Heading angle measured counterclockwise
%           from East toward North, in [-pi, pi]

% Normalize quaternion
q = q / norm(q);

qw = q(1);
qx = q(2);
qy = q(3);
qz = q(4);

% First column of Body-to-ENU rotation matrix
% (vehicle forward direction expressed in ENU)
%transforming the forward dicrection of vehicle into ENU and taking the
%first col (descringing the horiztal plane in ENU )
dE = 1 - 2*(qy^2 + qz^2);
dN = 2*(qx*qy + qw*qz);

% Calculate heading angle
psi = atan2(dN, dE);

end
