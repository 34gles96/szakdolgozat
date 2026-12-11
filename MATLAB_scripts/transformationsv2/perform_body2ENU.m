function p_enu = perform_body2ENU(p_body, T_enu_body)
%#codegen

    p_body_h = [p_body; single(1.0)];
    p_enu_h = T_enu_body * p_body_h;
    p_enu = p_enu_h(1:3);
end