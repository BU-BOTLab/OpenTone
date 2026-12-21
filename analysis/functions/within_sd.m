function sw = within_sd(ss, n)
%WITHIN_SD  Within-subject SD (Sw) pooled over sites, from each site's sum of squared deviations ss and
%   number of readings n.

sw = sqrt(sum(ss) / sum(n - 1));
end
