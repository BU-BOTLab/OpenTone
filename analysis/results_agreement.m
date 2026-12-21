function N = results_agreement(G, cfg)
%RESULTS_AGREEMENT  Agreement of OpenTone (CCM, cross-validated) with the DSM-4 (Section 3.4, Figures 6 and 7,
%   Table S4). The unit is the site: the mean of its readings; its category is that of the DSM-4's ITA. Limits of
%   agreement treat the sites of a participant as repeated measurements of that participant.

[~, catNames] = ita_category(0);
e = G.error;
ba = bland_altman(e, G.participant);
N = cell(0, 3);
item = "Agreement";
N(end+1, :) = {item, "Sites", height(G)};
N(end+1, :) = {item, "Participants", numel(unique(G.participant))};
N(end+1, :) = {item, "MAE (deg)", mean(abs(e))};
N(end+1, :) = {item, "RMSE (deg)", sqrt(mean(e .^ 2))};
N(end+1, :) = {item, "Bias (deg)", ba.bias};
N(end+1, :) = {item, "Lower 95% limit of agreement (deg)", ba.lo};
N(end+1, :) = {item, "Upper 95% limit of agreement (deg)", ba.hi};
for c = 1:6
    r = G.category == c;
    b = bland_altman(e(r), G.participant(r));
    N(end+1, :) = {item, catNames(c) + " sites, number", sum(r)}; %#ok<AGROW>
    N(end+1, :) = {item, catNames(c) + " sites, participants", numel(unique(G.participant(r)))}; %#ok<AGROW>
    N(end+1, :) = {item, catNames(c) + " sites, bias (deg)", b.bias}; %#ok<AGROW>
    N(end+1, :) = {item, catNames(c) + " sites, lower 95% limit of agreement (deg)", b.lo}; %#ok<AGROW>
    N(end+1, :) = {item, catNames(c) + " sites, upper 95% limit of agreement (deg)", b.hi}; %#ok<AGROW>
end
for s = cfg.sites
    r = G.site == s;
    b = bland_altman(e(r), G.participant(r));
    N(end+1, :) = {item, s + ", sites", sum(r)}; %#ok<AGROW>
    N(end+1, :) = {item, s + ", bias (deg)", b.bias}; %#ok<AGROW>
    N(end+1, :) = {item, s + ", lower 95% limit of agreement (deg)", b.lo}; %#ok<AGROW>
    N(end+1, :) = {item, s + ", upper 95% limit of agreement (deg)", b.hi}; %#ok<AGROW>
end

% Figure 6 (c, d): 95% intervals of the bias, by category and by site
for c = 1:6
    r = G.category == c;
    x = e(r);
    ci = bootstrap_ci(@(i, ~) mean(x(i)), G.participant(r), cfg.nBootstrap, cfg.bootstrapSeed + c);
    N(end+1, :) = {"Figure 6", catNames(c) + " sites, bias, 95% CI lower (deg)", ci(1)}; %#ok<AGROW>
    N(end+1, :) = {"Figure 6", catNames(c) + " sites, bias, 95% CI upper (deg)", ci(2)}; %#ok<AGROW>
end
for k = 1:numel(cfg.sites)
    r = G.site == cfg.sites(k);
    x = e(r);
    ci = bootstrap_ci(@(i, ~) mean(x(i)), G.participant(r), cfg.nBootstrap, cfg.bootstrapSeed + 100 + k);
    N(end+1, :) = {"Figure 6", cfg.sites(k) + ", bias, 95% CI lower (deg)", ci(1)}; %#ok<AGROW>
    N(end+1, :) = {"Figure 6", cfg.sites(k) + ", bias, 95% CI upper (deg)", ci(2)}; %#ok<AGROW>
end

% ITA categories of the two devices
a = category_agreement(G.category, G.opentone_category, 6);
C = accumarray([G.category G.opentone_category], 1, [6 6]);
N(end+1, :) = {item, "Sites in the same category (%)", 100 * a(1)};
N(end+1, :) = {item, "Sites within one category (%)", 100 * a(2)};
N(end+1, :) = {item, "Linearly weighted kappa", a(3)};
for c = 1:6
    N(end+1, :) = {item, catNames(c) + " sites in the same category (%)", 100 * C(c, c) / sum(C(c, :))}; %#ok<AGROW>
end
for i = 1:6
    for j = 1:6
        N(end+1, :) = {"Figure 7", "DSM-4 " + catNames(i) + ", OpenTone " + catNames(j) + ", sites", C(i, j)}; %#ok<AGROW>
    end
end

% Table S4: all sites, and without the dorsal index finger, with participant-bootstrap intervals
subsets = ["All sites", "Without dorsal index finger"];
labels = ["MAE (deg)", "Bias (deg)", "Lower 95% limit of agreement (deg)", "Upper 95% limit of agreement (deg)", ...
          "Sw, OpenTone (deg)", "Sw, DSM-4 (deg)"];
for k = 1:2
    H = G;
    if k == 2
        H = G(G.site ~= "Finger Dorsal", :);
    end
    est = table_s4(H, (1:height(H))', H.participant);
    ci = bootstrap_ci(@(i, draw) table_s4(H, i, draw), H.participant, cfg.nBootstrap, cfg.bootstrapSeed);
    N(end+1, :) = {"Table S4", subsets(k) + ", number of sites", height(H)}; %#ok<AGROW>
    for j = 1:numel(labels)
        N(end+1, :) = {"Table S4", subsets(k) + ", " + labels(j), est(j)}; %#ok<AGROW>
        N(end+1, :) = {"Table S4", subsets(k) + ", " + labels(j) + ", 95% CI lower", ci(1, j)}; %#ok<AGROW>
        N(end+1, :) = {"Table S4", subsets(k) + ", " + labels(j) + ", 95% CI upper", ci(2, j)}; %#ok<AGROW>
    end
end
end

function v = table_s4(H, i, subject)
e = H.error(i);
ba = bland_altman(e, subject);
v = [mean(abs(e)), mean(e), ba.lo, ba.hi, within_sd(H.ss_opentone(i), H.n(i)), within_sd(H.ss_dsm4(i), H.n(i))];
end
