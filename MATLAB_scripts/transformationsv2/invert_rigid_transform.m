function T_ba = invert_rigid_transform(T_ab)
%#codegen
% T_ab : B -> A
% T_ba : A -> B

    R_ab = T_ab(1:3,1:3);
    p_ab = T_ab(1:3,4);

    R_ba = R_ab.';
    p_ba = -R_ba * p_ab;

    T_ba = zeros(4,4);
    T_ba(1:3,1:3) = R_ba;
    T_ba(1:3,4)   = p_ba;
    T_ba(4,4)     = 1.0;
end