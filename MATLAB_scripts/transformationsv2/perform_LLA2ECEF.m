function p_ecef = perform_LLA2ECEF(lla)
%#codegen
% lla = [latitude; longitude; altitude]
% latitude/longitude [rad], altitude [m]

    a = 6378137.0;
    f = 1.0 / 298.257223563;
    e2 = f * (2.0 - f);

    phi    = lla(1);
    lambda = lla(2);
    h      = lla(3);

    sinPhi = sin(phi);
    cosPhi = cos(phi);

    N = a / sqrt(1.0 - e2 * sinPhi * sinPhi);

    X = (N + h) * cosPhi * cos(lambda);
    Y = (N + h) * cosPhi * sin(lambda);
    Z = (N * (1.0 - e2) + h) * sinPhi;

    p_ecef = [X; Y; Z];
end