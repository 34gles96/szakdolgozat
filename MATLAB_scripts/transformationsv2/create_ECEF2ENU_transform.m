function T_enu_ecef = create_ECEF2ENU_transform(refLla)
%#codegen
% Creates the constant ECEF -> ENU homogeneous transformation.

    phi    = refLla(1);
    lambda = refLla(2);

    sinPhi = sin(phi);
    cosPhi = cos(phi);
    sinLam = sin(lambda);
    cosLam = cos(lambda);

    R_enu_ecef = [ ...
        -sinLam,          cosLam,         0.0;
        -sinPhi*cosLam,  -sinPhi*sinLam, cosPhi;
         cosPhi*cosLam,   cosPhi*sinLam, sinPhi ];

    p_ecef0 = perform_LLA2ECEF(refLla);
    t_enu_ecef = -R_enu_ecef * p_ecef0;

    T_enu_ecef = zeros(4,4);
    T_enu_ecef(1:3,1:3) = R_enu_ecef;
    T_enu_ecef(1:3,4)   = t_enu_ecef;
    T_enu_ecef(4,4)     = 1.0;
end