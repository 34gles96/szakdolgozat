function T_body_camera = create_cam2body_transform(R_body_camera, p_body_camera)
%#codegen

    T_body_camera = zeros(4,4);
    T_body_camera(1:3,1:3) = R_body_camera;
    T_body_camera(1:3,4)   = p_body_camera;
    T_body_camera(4,4)     = single(1.0);
end