function J = mpcCost( ...
    U_vector, ...
    x_current, ...
    refHorizon, ...
    u_last_applied, ...
    Np, Ts, L, Q, R, S)
%#codegen

    % Control sequence currently evaluated by fmincon
    U = reshape(U_vector, 2, Np);

    % Start prediction from current estimated state
    x_predicted = x_current;

    % Previous real control
    u_previous = u_last_applied;

    J = 0;


    for k = 1:Np

        % Control at prediction step k
        % u = [steering angle; acceleration]
        u = U(:,k);


        % Predict next vehicle state
        x_predicted = bicycleModelDiscrete( ...
            x_predicted, ...
            u, ...
            Ts, ...
            L);


        % Desired state at this future step
        x_reference = refHorizon(:,k);


        % Tracking error
        error = x_predicted - x_reference;

        % Wrap heading error to [-pi, pi]
        error(3) = atan2( ...
            sin(error(3)), ...
            cos(error(3)));


        % Change in control
        controlChange = u - u_previous;


        % Cost
        J = J ...
            + error' * Q * error ...
            + u' * R * u ...
            + controlChange' * S * controlChange;


        % For the next predicted step
        u_previous = u;

    end

end