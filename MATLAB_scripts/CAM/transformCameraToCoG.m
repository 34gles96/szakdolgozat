
function p_body = transformCameraToCoG(p_camera, T_body_camera)
%#codegen
%
% Transform a 3D point from Camera to Body/CoG frame.
%
% Inputs:
% p_camera      [3x1] Point in camera optical frame [m]
% T_body_camera [4x4] Camera -> Body transformation
%
% Output:
% p_body        [3x1] Point in Body/CoG frame [m]

% Homogeneous camera point
p_camera_h = [p_camera; 1.0];

% Apply homogeneous transformation
p_body_h = T_body_camera * p_camera_h;

% Extract Cartesian coordinates
p_body = p_body_h(1:3);

end
