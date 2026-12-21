function ci = bootstrap_ci(statFn, clusters, nBoot, seed)
%BOOTSTRAP_CI  95% confidence interval by resampling participants with replacement.
%   statFn(rows, draw) returns a row vector computed from the given rows; draw gives, for each row, the number
%   of the draw that brought it in, so that a participant drawn twice counts as two participants.
%   ci(1, :) and ci(2, :) are the 2.5th and 97.5th percentiles.

[~, ~, ic] = unique(clusters);
k = max(ic);
rows = accumarray(ic, (1:numel(ic))', [], @(r) {r});
s0 = statFn((1:numel(ic))', ic);
boot = nan(nBoot, numel(s0));
rng(seed, 'twister');
for b = 1:nBoot
    pick = randi(k, k, 1);
    idx = vertcat(rows{pick});
    draw = repelem((1:k)', cellfun(@numel, rows(pick)));
    boot(b, :) = statFn(idx, draw);
end
ci = prctile(boot, [2.5 97.5], 1);
end
