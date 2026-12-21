function N = results_fitzpatrick(G, P, cfg)
%RESULTS_FITZPATRICK  ITA category of the volar forearm against the Fitzpatrick type participants chose for
%   themselves (Section 3.5, Tables S5 and S6, Figure S1). The categories Very light to Dark are taken as
%   types I to VI in order.

[~, catNames] = ita_category(0);
roman = ["I", "II", "III", "IV", "V", "VI"];
vf = G(G.site == "Volar Forearm", :);
[hasVf, i] = ismember(P.participant, vf.participant);
type = P.fitzpatrick_part2_type;
use = hasVf & ~isnan(type);
type = type(use);
who = P.participant(use);
ita = [vf.dsm4_ita(i(use)), vf.opentone_ita(i(use))];
devices = ["DSM-4", "OpenTone"];

N = cell(0, 3);
item = "Fitzpatrick type";
N(end+1, :) = {item, "Participants", numel(type)};
N(end+1, :) = {item, "Participants who did not choose a type", sum(isnan(P.fitzpatrick_part2_type))};
N(end+1, :) = {item, "Participants without a volar forearm measurement", sum(~hasVf)};

% Table S5
for t = 1:6
    x = ita(type == t, 1);
    N(end+1, :) = {"Table S5", roman(t) + ", participants", numel(x)}; %#ok<AGROW>
    N(end+1, :) = {"Table S5", roman(t) + ", DSM-4 ITA, mean (deg)", mean(x)}; %#ok<AGROW>
    N(end+1, :) = {"Table S5", roman(t) + ", DSM-4 ITA, SD (deg)", std(x)}; %#ok<AGROW>
end

% Table S6 and Figure S1
level = 7 - ita_category(ita);
stat = @(r, ~) [category_agreement(level(r, 1), type(r), 6), category_agreement(level(r, 2), type(r), 6)];
est = stat((1:numel(type))');
ci = bootstrap_ci(stat, who, cfg.nBootstrap, cfg.bootstrapSeed);
labels = ["same type (%)", "within one type (%)", "linearly weighted kappa"];
scale = [100 100 1];
for d = 1:2
    for j = 1:3
        c = 3 * (d - 1) + j;
        N(end+1, :) = {"Table S6", devices(d) + ", " + labels(j), scale(j) * est(c)}; %#ok<AGROW>
        N(end+1, :) = {"Table S6", devices(d) + ", " + labels(j) + ", 95% CI lower", scale(j) * ci(1, c)}; %#ok<AGROW>
        N(end+1, :) = {"Table S6", devices(d) + ", " + labels(j) + ", 95% CI upper", scale(j) * ci(2, c)}; %#ok<AGROW>
    end
    M = accumarray([ita_category(ita(:, d)), type], 1, [6 6]);
    for a = 1:6
        for b = 1:6
            N(end+1, :) = {"Figure S1", devices(d) + ", " + catNames(a) + ", type " + roman(b) + ", participants", M(a, b)}; %#ok<AGROW>
        end
    end
end
end
