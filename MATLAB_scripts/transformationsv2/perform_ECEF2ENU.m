function p_enu = perform_ECEF2ENU(p_ecef, T_enu_ecef)
%#codegen

    p_ecef_h = [p_ecef; 1.0];
    p_enu_h = T_enu_ecef * p_ecef_h;
    p_enu = p_enu_h(1:3);
end