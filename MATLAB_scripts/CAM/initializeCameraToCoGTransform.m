
function T_body_camera = initializeCameraToCoGTransform( ...
    camera_pos_V, camera_dir_V, camera_up_V, cog_pos_V)
%#codegen
%
% Initialize Camera -> Body/CoG homogeneous transformation.
%
% Inputs:
% camera_pos_V [3x1] Camera mounting position in BeamNG
% camera_dir_V [3x1] Camera forward direction in BeamNG
% camera_up_V  [3x1] Camera upward direction in BeamNG
% cog_pos_V    [3x1] CoG position in BeamNG vehicle frame
%
% Output:
% T_body_camera [4x4] Camera -> Body/CoG transformation
%
% Conventions:
% BeamNG: X left, Y backward, Z up
% Body:   X forward, Y left, Z up
% Camera: X right, Y down, Z forward

%% 1. BeamNG -> Body rotation

R_body_V = [ ...
     0, -1,  0;
     1,  0,  0;
     0,  0,  1
];

%% 2. Construct camera axes in BeamNG frame

% Camera Z-axis: forward
z_camera_V = camera_dir_V / norm(camera_dir_V);

% Camera X-axis: right
x_camera_V = cross(z_camera_V, camera_up_V);
x_camera_V = x_camera_V / norm(x_camera_V);

% Camera Y-axis: down
y_camera_V = cross(z_camera_V, x_camera_V);

% Camera -> BeamNG rotation
R_V_camera = [ ...
    x_camera_V, y_camera_V, z_camera_V
];

%% 3. Camera -> Body rotation

R_body_camera = R_body_V * R_V_camera;

%% 4. Camera mounting vector relative to CoG

% CoG -> Camera, expressed in BeamNG coordinates
r_camera_V = camera_pos_V - cog_pos_V;

% Express mounting vector in Body coordinates
r_camera_body = R_body_V * r_camera_V;

%% 5. Construct homogeneous transformation

T_body_camera = eye(4);

T_body_camera(1:3,1:3) = R_body_camera;
T_body_camera(1:3,4) = r_camera_body;

end
