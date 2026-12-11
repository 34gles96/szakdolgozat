function T_b_c = createTransfromCam2Body(...
    x_c_in_b, y_c_in_b, z_c_in_b, origin_c_in_b)
%#codegen
%
% Inputs:       cam frame expressed in body frame: orientation, tranlation
%   x_c_in_b       type: single 3x1         
%   y_c_in_b       type: single 3x1
%   z_c_in_b       type: single 3x1
%   origin_c_in_b  type: single 3x1
%
% Output:       Homogeneous transformation matrix
%   T_b_c          single 4x4       

% Rotation matrix: camera axes expressed in body frame
R_b_c = zeros(3, 3, 'single');

R_b_c(:,1) = x_c_in_b;
R_b_c(:,2) = y_c_in_b;
R_b_c(:,3) = z_c_in_b;

% Homogeneous transformation matrix
T_b_c = zeros(4, 4, 'single');

T_b_c(1:3, 1:3) = R_b_c;
T_b_c(1:3, 4)   = origin_c_in_b;
T_b_c(4, 4)     = single(1.0);

end