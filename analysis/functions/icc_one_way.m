function r = icc_one_way(Y, alpha)
%ICC_ONE_WAY  ICC(1,1): one-way random effects, single measurement (Shrout and Fleiss 1979), with its
%   confidence interval. Rows of Y are participants, columns are repeated measurements.

[n, k] = size(Y);
msb = k * sum((mean(Y, 2) - mean(Y, 'all')) .^ 2) / (n - 1);
msw = sum((Y - mean(Y, 2)) .^ 2, 'all') / (n * (k - 1));
F = msb / msw;
fl = F / f_quantile(1 - alpha / 2, n - 1, n * (k - 1));
fu = F * f_quantile(1 - alpha / 2, n * (k - 1), n - 1);
r = [(msb - msw) / (msb + (k - 1) * msw), (fl - 1) / (fl + k - 1), (fu - 1) / (fu + k - 1)];
end
