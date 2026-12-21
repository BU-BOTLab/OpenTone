function ba = bland_altman(d, subject)
%BLAND_ALTMAN  Bias and 95% limits of agreement with several differences per subject.
%   Bland and Altman (2007), the case where the true value varies: the SD of a difference combines the
%   between-subject and the within-subject variance of a one-way analysis of variance.

[g, ~] = findgroups(subject);
k = max(g);
N = numel(d);
m = accumarray(g, 1);
mi = accumarray(g, d) ./ m;
dbar = mean(d);
ssW = sum((d - mi(g)) .^ 2);
ssB = sum(m .* (mi - dbar) .^ 2);
if N == k
    msW = 0;                          % one difference per subject
else
    msW = ssW / (N - k);
end
msB = ssB / (k - 1);
divisor = (N ^ 2 - sum(m .^ 2)) / ((k - 1) * N);
sB2 = max((msB - msW) / divisor, 0);
ba.bias = dbar;
ba.sd = sqrt(sB2 + msW);
ba.lo = dbar - 1.96 * ba.sd;
ba.hi = dbar + 1.96 * ba.sd;
end
