function N = results_operators(O, D, ccm)
%RESULTS_OPERATORS  The operator study (Sections 2.9, 3.7 and 3.8, Figure 9, Figure S2).
%   OpenTone ITA of each reading: normalized with the references that its operator took with that unit for that
%   participant, then the final CCM. The unit is the site mean of one operator's three readings. A DSM-4 reading
%   without ITA is left out of its site mean. ICC(A,1) compares the three operators; ICC(1,1) compares operator 1's
%   first and repeated readings with unit A.

sites = ["Volar Forearm", "Index Fingertip", "Forehead"];
parts = unique(O.participant);
raw = O{:, ["opentone_r", "opentone_g", "opentone_b"]};
white = O{:, ["white_r", "white_g", "white_b"]};
dark = O{:, ["dark_r", "dark_g", "dark_b"]};
O.ita = xyz_to_ita(((raw - dark) ./ (white - dark)) * ccm);
noIta = isnan(D.dsm4_ita);
D = D(~noIta, :);
mean_of = @(X, p, s, op) mean(X.ita(X.participant == p & X.site == s & X.operator == op));

N = cell(0, 3);
item = "Operators";
N(end+1, :) = {item, "DSM-4 readings without ITA", sum(noIta)};
first = O(O.unit == "A" & O.block == "Main", :);
again = O(O.unit == "A" & O.block == "Repeat", :);
D.ita = D.dsm4_ita;
for s = sites
    Yot = zeros(numel(parts), 3);
    Yds = zeros(numel(parts), 3);
    Yrep = zeros(numel(parts), 2);
    for i = 1:numel(parts)
        for op = 1:3
            Yot(i, op) = mean_of(first, parts(i), s, op);
            Yds(i, op) = mean_of(D, parts(i), s, op);
        end
        Yrep(i, :) = [Yot(i, 1), mean_of(again, parts(i), s, 1)];
        N(end+1, :) = {"Figure 9", "OpenTone, participant " + parts(i) + ", " + s + ", operator 1 (deg)", Yot(i, 1)}; %#ok<AGROW>
        N(end+1, :) = {"Figure 9", "OpenTone, participant " + parts(i) + ", " + s + ", operator 2 (deg)", Yot(i, 2)}; %#ok<AGROW>
        N(end+1, :) = {"Figure 9", "OpenTone, participant " + parts(i) + ", " + s + ", operator 3 (deg)", Yot(i, 3)}; %#ok<AGROW>
        N(end+1, :) = {"Figure 9", "OpenTone, participant " + parts(i) + ", " + s + ", operator 1 repeat (deg)", Yrep(i, 2)}; %#ok<AGROW>
        N(end+1, :) = {"Figure 9", "DSM-4, participant " + parts(i) + ", " + s + ", operator 1 (deg)", Yds(i, 1)}; %#ok<AGROW>
        N(end+1, :) = {"Figure 9", "DSM-4, participant " + parts(i) + ", " + s + ", operator 2 (deg)", Yds(i, 2)}; %#ok<AGROW>
        N(end+1, :) = {"Figure 9", "DSM-4, participant " + parts(i) + ", " + s + ", operator 3 (deg)", Yds(i, 3)}; %#ok<AGROW>
    end
    icc = [icc_two_way(Yot, 0.05); icc_one_way(Yrep, 0.05); icc_two_way(Yds, 0.05)];
    labels = ["OpenTone, inter-operator ICC", "OpenTone, intra-operator ICC", "DSM-4, inter-operator ICC"];
    for a = 1:3
        N(end+1, :) = {item, labels(a) + ", " + s, icc(a, 1)}; %#ok<AGROW>
        N(end+1, :) = {item, labels(a) + ", " + s + ", 95% CI lower", icc(a, 2)}; %#ok<AGROW>
        N(end+1, :) = {item, labels(a) + ", " + s + ", 95% CI upper", icc(a, 3)}; %#ok<AGROW>
    end
end

% second unit: operator 1's readings with unit B against operator 1's repeated readings with unit A, taken just
% before them
item = "Second unit";
unitB = O(O.unit == "B", :);
P = table();
for i = 1:numel(parts)
    for s = sites
        P = [P; table(parts(i), s, mean_of(again, parts(i), s, 1), mean_of(unitB, parts(i), s, 1), ...
            mean_of(first, parts(i), s, 1), 'VariableNames', {'participant', 'site', 'a', 'b', 'aFirst'})]; %#ok<AGROW>
    end
end
d = P.b - P.a;
m = (P.a + P.b) / 2;
nP = numel(parts);
ba = bland_altman(d, P.participant);
pm = splitapply(@mean, d, findgroups(P.participant));
biasCi = mean(d) + [-1 1] * t_quantile(0.975, nP - 1) * std(pm) / sqrt(nP);
X = [ones(numel(d), 1), m];
beta = X \ d;
res = d - X * beta;
se = sqrt(diag(inv(X' * X)) * sum(res .^ 2) / (numel(d) - 2));
slopeCi = beta(2) + [-1 1] * t_quantile(0.975, numel(d) - 2) * se(2);
same = P.a - P.aFirst;
N(end+1, :) = {item, "Pairs of site means", numel(d)};
N(end+1, :) = {item, "Bias, unit B minus unit A (deg)", ba.bias};
N(end+1, :) = {item, "Bias, 95% CI lower (deg)", biasCi(1)};
N(end+1, :) = {item, "Bias, 95% CI upper (deg)", biasCi(2)};
N(end+1, :) = {item, "Lower 95% limit of agreement (deg)", ba.lo};
N(end+1, :) = {item, "Upper 95% limit of agreement (deg)", ba.hi};
N(end+1, :) = {item, "MAE (deg)", mean(abs(d))};
N(end+1, :) = {item, "RMSE (deg)", sqrt(mean(d .^ 2))};
N(end+1, :) = {item, "Slope of the difference against the mean ITA (deg per deg)", beta(2)};
N(end+1, :) = {item, "Slope, 95% CI lower", slopeCi(1)};
N(end+1, :) = {item, "Slope, 95% CI upper", slopeCi(2)};
N(end+1, :) = {item, "Mean ITA of the two units, lowest (deg)", min(m)};
N(end+1, :) = {item, "Mean ITA of the two units, highest (deg)", max(m)};
N(end+1, :) = {item, "Unit A, operator 1's repeat minus first readings, MAE (deg)", mean(abs(same))};
for s = sites
    r = P.site == s;
    N(end+1, :) = {item, s + ", bias, unit B minus unit A (deg)", mean(d(r))}; %#ok<AGROW>
    N(end+1, :) = {item, s + ", MAE, unit B minus unit A (deg)", mean(abs(d(r)))}; %#ok<AGROW>
    N(end+1, :) = {item, s + ", MAE, unit A, operator 1's repeat minus first readings (deg)", mean(abs(same(r)))}; %#ok<AGROW>
end
end
