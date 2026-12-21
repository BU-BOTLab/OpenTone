function r = icc_two_way(Y, alpha)
%ICC_TWO_WAY  ICC(A,1): two-way random effects, absolute agreement, single measurement (McGraw and Wong
%   1996), with its confidence interval. Rows of Y are participants, columns are operators.

[n, k] = size(Y);
gm = mean(Y, 'all');
ssr = k * sum((mean(Y, 2) - gm) .^ 2);
ssc = n * sum((mean(Y, 1) - gm) .^ 2);
sse = sum((Y - gm) .^ 2, 'all') - ssr - ssc;
msr = ssr / (n - 1);
msc = ssc / (k - 1);
mse = sse / ((n - 1) * (k - 1));
icc = (msr - mse) / (msr + (k - 1) * mse + k * (msc - mse) / n);
a = k * icc / (n * (1 - icc));
b = 1 + k * icc * (n - 1) / (n * (1 - icc));
v = (a * msc + b * mse) ^ 2 / ((a * msc) ^ 2 / (k - 1) + (b * mse) ^ 2 / ((n - 1) * (k - 1)));
fl = f_quantile(1 - alpha / 2, n - 1, v);
fu = f_quantile(1 - alpha / 2, v, n - 1);
lo = n * (msr - fl * mse) / (fl * (k * msc + (k * n - k - n) * mse) + n * msr);
hi = n * (fu * msr - mse) / (k * msc + (k * n - k - n) * mse + n * fu * msr);
r = [icc lo hi];
end
