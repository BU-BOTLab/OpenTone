function [XYZ, Lab, ITA] = opentone_ita(reading, white, dark, calibration)
%OPENTONE_ITA  CIE XYZ, CIE L*a*b* and ITA from OpenTone readings.
%   [XYZ, Lab, ITA] = OPENTONE_ITA(reading, white, dark)
%   [XYZ, Lab, ITA] = OPENTONE_ITA(reading, white, dark, calibration)
%
%   reading      N-by-3 readings [R G B] in counts, one row per reading.
%   white        1-by-3 or N-by-3 white reference reading [R G B].
%   dark         1-by-3 or N-by-3 dark reference reading [R G B].
%   calibration  'ccm' (default), 'poly2' or 'rootpoly2'.
%
%   XYZ          N-by-3 CIE XYZ (white point Yn = 100).
%   Lab          N-by-3 CIE L*a*b* (D65, CIE 1964 10-degree observer).
%   ITA          N-by-1 individual typology angle in degrees.
%
%   The method is described in calibration/README.md.

if nargin < 4
    calibration = 'ccm';
end
if size(reading, 2) ~= 3 || size(white, 2) ~= 3 || size(dark, 2) ~= 3
    error('opentone_ita:size', 'reading, white and dark must have three columns [R G B].');
end
n = size(reading, 1);
if ~any(size(white, 1) == [1 n]) || ~any(size(dark, 1) == [1 n])
    error('opentone_ita:size', 'white and dark must have one row, or one row per reading.');
end
span = white - dark;
if any(span(:) <= 0)
    error('opentone_ita:references', 'Each white reference must be larger than its dark reference.');
end

% normalize each channel to the references
rgb = (reading - dark) ./ span;
R = rgb(:, 1); G = rgb(:, 2); B = rgb(:, 3);

% CIE XYZ = terms * M; M has one row per term and columns X, Y, Z
switch lower(calibration)
    case 'ccm'
        terms = [R G B];
        M = [
              37.8154525853579     9.6577227277445   -21.5253316757082;   % R
              93.6979173094756    112.148478354658    -21.513793507596;   % G
             -63.1807870100425   -44.4037775791368    120.463904329788;   % B
        ];
    case 'poly2'
        terms = [ones(size(R)) R G B R.^2 G.^2 B.^2 R.*G G.*B R.*B];
        M = [
             0.753509594937527   0.215473633580063    1.20655901562267;   % 1
              99.3446980426119    66.1891391201828    14.8114045376822;   % R
              -200.88082508778   -167.606430477744    -210.13447326557;   % G
              186.088372309544    199.309559357994    276.570926951955;   % B
             -435.624197136044   -408.247982920224   -167.463282231657;   % R^2
              257.057645483291    197.367505147855    338.824710292287;   % G^2
              1321.99030287611    1279.12814085268     726.01562032528;   % B^2
              1535.16977323747    1512.95546197542    657.739567278044;   % RG
             -1968.80988791073   -1845.66963354824   -1137.34828009882;   % GB
             -733.705818043151   -766.456062758078   -416.866706660009;   % RB
        ];
    case 'rootpoly2'
        if any([R.*G; G.*B; R.*B] < 0)
            error('opentone_ita:rootpoly2', 'rootpoly2 needs non-negative products of the normalized channels.');
        end
        terms = [R G B sqrt(R.*G) sqrt(G.*B) sqrt(R.*B)];
        M = [
             -141.034748368268   -198.722579890492    75.1858630354653;   % R
             -1371.75570430213   -1412.05758414371   -630.534712798234;   % G
                936.8685331328    678.189236680504    721.367183656354;   % B
              2239.38365598269    2104.83896491761    883.687083160699;   % sqrt(RG)
              303.842384888497    591.243854508413    183.597320242708;   % sqrt(GB)
             -1889.96096255292    -1679.4164367548   -1146.21945366234;   % sqrt(RB)
        ];
    otherwise
        error('opentone_ita:calibration', 'calibration must be ''ccm'', ''poly2'' or ''rootpoly2''.');
end
XYZ = terms * M;

% CIE L*a*b* with the white point of D65 and the 10-degree observer
Xn = 94.811; Yn = 100.000; Zn = 107.304;
fx = labf(XYZ(:, 1) ./ Xn);
fy = labf(XYZ(:, 2) ./ Yn);
fz = labf(XYZ(:, 3) ./ Zn);
L = 116 .* fy - 16;
a = 500 .* (fx - fy);
b = 200 .* (fy - fz);
Lab = [L a b];
ITA = atan2d(L - 50, b);
end

function v = labf(t)
% CIE L*a*b* function: cube root, linear below (6/29)^3.
d = 6 / 29;
v = t ./ (3 * d^2) + 4 / 29;
hi = t > d^3;
v(hi) = nthroot(t(hi), 3);
end
