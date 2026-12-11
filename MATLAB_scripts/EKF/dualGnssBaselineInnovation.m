function [innovation, ...
          bMeasured_ENU, ...
          bPredicted_ENU, ...
          H_bq] = ...
    dualGnssBaselineInnovation( ...
        p1_ENU, ...
        p2_ENU, ...
        bBody, ...
        q)
%#codegen
%
% Dual-GNSS baseline measurement model.
%
% Inputs:
%
% p1_ENU : 3x1 position of antenna 1 in ENU
% p2_ENU : 3x1 position of antenna 2 in ENU
%
% bBody :
%
% known antenna baseline in body coordinates
%
%     bBody = p2_body - p1_body
%
% q :
%
% Body -> ENU quaternion
%
%     q = [qw qx qy qz]'


%% =========================================================
% 1. MEASURED BASELINE
% =========================================================

bMeasured_ENU = ...
    p2_ENU - p1_ENU;


%% =========================================================
% 2. NORMALIZE QUATERNION
% =========================================================

q = q / norm(q);

qw = q(1);
qx = q(2);
qy = q(3);
qz = q(4);


%% =========================================================
% 3. BODY -> ENU ROTATION MATRIX
% =========================================================

R_ENU_BODY = [
    1 - 2*(qy*qy + qz*qz), ...
    2*(qx*qy - qw*qz), ...
    2*(qx*qz + qw*qy);

    2*(qx*qy + qw*qz), ...
    1 - 2*(qx*qx + qz*qz), ...
    2*(qy*qz - qw*qx);

    2*(qx*qz - qw*qy), ...
    2*(qy*qz + qw*qx), ...
    1 - 2*(qx*qx + qy*qy)
];


%% =========================================================
% 4. PREDICTED BASELINE
%
% h_b(x) =
%
% R_ENU_BODY(q) * b_body
% =========================================================

bPredicted_ENU = ...
    R_ENU_BODY * bBody;


%% =========================================================
% 5. BASELINE INNOVATION
%
% y_b =
%
% measured - predicted
% =========================================================

innovation = ...
    bMeasured_ENU ...
    - bPredicted_ENU;


%% =========================================================
% 6. JACOBIAN OF PREDICTED BASELINE W.R.T QUATERNION
%
% H_bq =
%
% d [R(q)b] / dq
%
% size = 3x4
% =========================================================

bx = bBody(1);
by = bBody(2);
bz = bBody(3);


H_bq = 2.0 * [

    -qz*by + qy*bz, ...
     qy*by + qz*bz, ...
    -2*qy*bx + qx*by + qw*bz, ...
    -2*qz*bx - qw*by + qx*bz;

     qz*bx - qx*bz, ...
     qy*bx - 2*qx*by - qw*bz, ...
     qx*bx + qz*bz, ...
     qw*bx - 2*qz*by + qy*bz;

    -qy*bx + qx*by, ...
     qz*bx + qw*by - 2*qx*bz, ...
    -qw*bx + qz*by - 2*qy*bz, ...
     qx*bx + qy*by
];

end