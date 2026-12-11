function R_body_sensor = create_IMU2body_rotation( ...
    x_sensor_body, ...
    y_sensor_body, ...
    z_sensor_body)
%#codegen
%
% Inputs:
%   x_sensor_body = sensor x-axis expressed in body coordinates
%   y_sensor_body = sensor y-axis expressed in body coordinates
%   z_sensor_body = sensor z-axis expressed in body coordinates
%
% Output:
%   R_body_sensor = rotation matrix Sensor -> Body

x_sensor_body = ...
    x_sensor_body / norm(x_sensor_body);

y_sensor_body = ...
    y_sensor_body / norm(y_sensor_body);

z_sensor_body = ...
    z_sensor_body / norm(z_sensor_body);


R_body_sensor = [ ...
    x_sensor_body, ...
    y_sensor_body, ...
    z_sensor_body ];

end