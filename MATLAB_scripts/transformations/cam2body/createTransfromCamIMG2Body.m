function pts_body = createTransfromCamIMG2Body(pts_cam, T_cam2body)
    % CREATETRANSFROMCAM2BODY Transforms 3D points using a 4x4 homogeneous matrix.
    %
    % Inputs:
    %   pts_cam    - 3xN matrix of points in the camera frame [X; Y; Z]
    %   T_cam2body - 4x4 homogeneous transformation matrix (Camera -> Body)
    %
    % Output:
    %   pts_body   - 3xN matrix of points in the body/robot frame [X; Y; Z]

    % Get the number of points dynamically
    num_pts = size(pts_cam, 2);

    % Optional: declare variable size bounds for MATLAB Coder code optimization
    coder.varsize('pts_body', [3, 1000], [false, true]);

    % Step 1: Convert 3xN Cartesian coordinates to 4xN homogeneous coordinates
    pts_cam_homog = [pts_cam; ones(1, num_pts, 'like', pts_cam)];

    % Step 2: Apply the 4x4 homogeneous transformation matrix
    pts_body_homog = T_cam2body * pts_cam_homog;

    % Step 3: Strip the homogeneous scaling row back down to 3xN Cartesian coordinates
    pts_body = pts_body_homog(1:3, :);
end