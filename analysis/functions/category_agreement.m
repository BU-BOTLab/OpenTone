function v = category_agreement(a, b, k)
%CATEGORY_AGREEMENT  [share in the same category, share within one category, linearly weighted kappa] of two
%   ratings a and b on the levels 1 to k.

p = accumarray([a b], 1, [k k]) / numel(a);
[i, j] = ndgrid(1:k, 1:k);
w = 1 - abs(i - j) / (k - 1);
po = sum(w .* p, 'all');
pe = sum(w .* (sum(p, 2) * sum(p, 1)), 'all');
v = [mean(a == b), mean(abs(a - b) <= 1), (po - pe) / (1 - pe)];
end
