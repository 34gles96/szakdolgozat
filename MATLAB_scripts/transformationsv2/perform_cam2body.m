function p_body = perform_cam2body(p_camera, T_body_camera)
%#codegen

    p_camera_h = [p_camera; single(1.0)];
    p_body_h = T_body_camera * p_camera_h;
    p_body = p_body_h(1:3);
end