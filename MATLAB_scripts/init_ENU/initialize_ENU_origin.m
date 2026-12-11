function [p_ecef0, T_enu_ecef] = initialize_ENU_origin(lla0)
%#codegen
phi = lla0(1);
lambda = lla0(2);
h = lla0(3);


%constant values during trasnfromation from LLA 2 Ecef

a=6378137;
f = 1/298.257223563; %Earth fattening
e2 = f*(2-f);
N = a/sqrt(1-e2*sin(phi)^2); % prime vecrtical radius

%trasnfromation the inital positiom from LLA to Ecef (WGS84 equations)
X_0 = (N+h)*cos(phi)*cos(lambda);
Y_0 = (N+h)*cos(phi)*sin(lambda);
Z_0 = (N*(1-e2)+h)*sin(phi);

%creating inital pos in ECEF that is origin of ENU frame
p_ecef0 = [X_0; Y_0; Z_0];



%construction the rotation transfromation from ecef to ENU
sinLam = sin(lambda);
cosLam = cos(lambda);
sinPhi = sin(phi);
cosPhi = cos(phi);
R_enu_ecef = [ ...
    -sinLam,             cosLam,            0.0;
    -sinPhi*cosLam,     -sinPhi*sinLam,     cosPhi;
     cosPhi*cosLam,      cosPhi*sinLam,      sinPhi ];


%hom transfromation is described by : p_enu = R*p_ecef - R*p_ecef0
%homogenius translation
t_enu_ecef = -R_enu_ecef*p_ecef0;

%connstruction the fix homogenus transfromation matix: 'rotation + translation'
T_enu_ecef = zeros(4,4);
T_enu_ecef(1:3,1:3) = R_enu_ecef;
T_enu_ecef(1:3, 4) = t_enu_ecef;
T_enu_ecef(4,4) = 1;



end