function [ita, lab] = xyz_to_ita(xyz)
%XYZ_TO_ITA  ITA in degrees, and CIE L*a*b*, from CIE XYZ (n-by-3).
%   Illuminant D65, CIE 1964 10-degree observer, white point scaled to Y = 100.

white = [94.811 100.000 107.304];
f = xyz ./ white;
d = 6 / 29;
small = f <= d ^ 3;
f(small) = f(small) / (3 * d ^ 2) + 4 / 29;
f(~small) = nthroot(f(~small), 3);
L = 116 * f(:, 2) - 16;
a = 500 * (f(:, 1) - f(:, 2));
b = 200 * (f(:, 2) - f(:, 3));
lab = [L a b];
ita = atan2d(L - 50, b);
end
