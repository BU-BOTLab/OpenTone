function [G, g] = site_means(T, columns)
%SITE_MEANS  One row per participant and site: the number of readings n and the mean of each named column.
%   Rows are in order of participant, then site name. g gives the row of G of each reading of T.

[g, participant, site] = findgroups(T.participant, T.site);
G = table(participant, site);
G.n = accumarray(g, 1);
for c = string(columns)
    G.(c) = splitapply(@mean, T.(c), g);
end
end
