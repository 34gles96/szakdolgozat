function T_enu_body = create_body2ENU_transform(R_enu_body, p_enu_body)
%#codegen
% This transform generally changes with time.

    T_enu_body = zeros(4,4);
    T_enu_body(1:3,1:3) = R_enu_body;
    T_enu_body(1:3,4)   = p_enu_body;
    T_enu_body(4,4)     = single(1.0);
end
