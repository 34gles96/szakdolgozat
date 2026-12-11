function p_a = perform_point_transform(T_ab, p_b)
%#codegen
% Generic homogeneous point transformation.
% T_ab : B -> A

    p_b_h = [p_b; single(1.0)];
    p_a_h = T_ab * p_b_h;
    p_a = p_a_h(1:3);
end
