function x_predicted = bicycleModelDiscrete( ...
    x_current, ...
    u, ...
    Ts, ...
    L)
%#codegen

    % State:   x = [X; Y; psi; v]
    % Control: u = [delta; a]

    X   = x_current(1);
    Y   = x_current(2);
    psi = x_current(3);
    v   = x_current(4);

    delta = u(1);
    a     = u(2);


    % Continuous-time kinematic bicycle model
    X_dot   = v * cos(psi);
    Y_dot   = v * sin(psi);
    psi_dot = (v / L) * tan(delta);
    v_dot   = a;


    % Euler discretization
    x_predicted = zeros(4,1);

    x_predicted(1) = X   + Ts * X_dot;
    x_predicted(2) = Y   + Ts * Y_dot;
    x_predicted(3) = psi + Ts * psi_dot;
    x_predicted(4) = v   + Ts * v_dot;


    % Wrap heading to [-pi, pi]
    x_predicted(3) = atan2( ...
    sin(x_predicted(3)), ...
    cos(x_predicted(3)));

end