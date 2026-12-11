function [u_optimal, U_optimal] = ...
    mpcController(x_current, refHorizon, u_last_applied, params)
%#codegen

    
    % Fixed prediction horizon for generated C++ code
    Np = 10;
    
    % Validate the runtime configuration
    assert(params.Np == Np);
    
    % Validate the reference matrix
    assert(size(refHorizon, 1) == 4);
    assert(size(refHorizon, 2) == Np);

    Ts = params.Ts;
    L  = params.L;

    % MPC parameters
    Ts = params.Ts;
    L  = params.L;  

    Q = params.Q;   % State tracking error
    R = params.R;   % Control effort
    S = params.S;   % Control change

    deltaMax = params.deltaMax;
    aMin = params.aMin;
    aMax = params.aMax;


    % Initial guess for fmincon:
    % use the last applied control over the whole prediction horizon
    U_initial = repmat(u_last_applied, Np, 1);


    % Control limits
    lowerBound = repmat([-deltaMax; aMin], Np, 1);
    upperBound = repmat([ deltaMax; aMax], Np, 1);


    % @(U_vector) declares U_vector as the input of this function.
    % fmincon supplies and changes U_vector during optimization.
    costFunction = @(U_vector) mpcCost( ...
        U_vector, ...
        x_current, ...
        refHorizon, ...
        u_last_applied, ...
        Np, Ts, L, Q, R, S);


  %  options = optimoptions( ...
   %     'fmincon', ...
    %    'Algorithm', 'sqp', ...
     %   'Display', 'none');

options = optimoptions( ...
    'fmincon', ...
    'Algorithm', 'sqp', ...
    'MaxIterations', 50 ...
   );

    % Find the optimal future control sequence
    U_optimal_vector = fmincon( ...
        costFunction, ...
        U_initial, ...
        [], [], [], [], ...
        lowerBound, ...
        upperBound, ...
        [], ...
        options);


    
    U_optimal = reshape(U_optimal_vector, 2, Np);


    % Receding horizon:
    % apply only the first optimized control
    u_optimal = U_optimal(:,1);

end