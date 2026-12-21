function A = calibration_terms(method, R, G, B)
%CALIBRATION_TERMS  Terms of a calibration, from normalized R, G, B (column vectors).
%   XYZ = A * M, where M is fitted by least squares.

one = ones(size(R));
switch method
    case "ccm"           % 3 x 3 matrix
        A = [R G B];
    case "poly2"         % second-order polynomial
        A = [one R G B R.^2 G.^2 B.^2 R.*G G.*B R.*B];
    case "rootpoly2"     % second-order root-polynomial
        A = [R G B sqrt(R.*G) sqrt(G.*B) sqrt(R.*B)];
    case "poly1"         % first-order polynomial: 3 x 3 matrix and a constant
        A = [R G B one];
end
end
