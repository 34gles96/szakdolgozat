function T_ac = compose_rigid_transforms(T_ab, T_bc)
%#codegen
% T_ab : B -> A
% T_bc : C -> B
% T_ac : C -> A

    T_ac = T_ab * T_bc;
end