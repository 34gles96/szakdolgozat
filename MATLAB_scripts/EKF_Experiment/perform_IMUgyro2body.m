function omega_body = perform_IMUgyro2body( ...
    omega_sensor, ...
    R_body_sensor)
%#codegen
%
% omega_sensor = angular velocity measured in sensor frame
% omega_body   = same angular velocity expressed in body frame

omega_body = ...
    R_body_sensor * omega_sensor;

end