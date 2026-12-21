function N = results_repeatability(G, P, cfg)
%RESULTS_REPEATABILITY  Within-subject SD of the replicate readings (Section 3.6, Figure 8), and the results by
%   sex and age (Tables S7 and S8).

[~, catNames] = ita_category(0);
N = cell(0, 3);
item = "Repeatability";
N(end+1, :) = {item, "Sw, OpenTone (deg)", within_sd(G.ss_opentone, G.n)};
N(end+1, :) = {item, "Sw, DSM-4 (deg)", within_sd(G.ss_dsm4, G.n)};
for s = cfg.sites
    r = G.site == s;
    N(end+1, :) = {item, s + ", Sw, OpenTone (deg)", within_sd(G.ss_opentone(r), G.n(r))}; %#ok<AGROW>
    N(end+1, :) = {item, s + ", Sw, DSM-4 (deg)", within_sd(G.ss_dsm4(r), G.n(r))}; %#ok<AGROW>
end
for c = 1:6
    r = G.category == c;
    N(end+1, :) = {item, catNames(c) + " sites, Sw, OpenTone (deg)", within_sd(G.ss_opentone(r), G.n(r))}; %#ok<AGROW>
    N(end+1, :) = {item, catNames(c) + " sites, Sw, DSM-4 (deg)", within_sd(G.ss_dsm4(r), G.n(r))}; %#ok<AGROW>
end

% Figure 8: 95% intervals of Sw, all sites, by site and by category
labels = ["All sites", cfg.sites, catNames + " sites"];
members = [true(height(G), 1), G.site == cfg.sites, G.category == (1:6)];
seeds = cfg.bootstrapSeed + [0, 1:numel(cfg.sites), 200 + (1:6)];
for j = 1:numel(labels)
    r = members(:, j);
    n = G.n(r);
    for device = ["OpenTone", "DSM-4"]
        if device == "OpenTone", ss = G.ss_opentone(r); else, ss = G.ss_dsm4(r); end
        ci = bootstrap_ci(@(i, ~) within_sd(ss(i), n(i)), G.participant(r), cfg.nBootstrap, seeds(j));
        N(end+1, :) = {"Figure 8", labels(j) + ", Sw, " + device + ", 95% CI lower (deg)", ci(1)}; %#ok<AGROW>
        N(end+1, :) = {"Figure 8", labels(j) + ", Sw, " + device + ", 95% CI upper (deg)", ci(2)}; %#ok<AGROW>
    end
end

% Table S7: by sex and by age
groups = ["Female", "Male", "20-29", "30-39", "40-69"];
member = group_members(G.participant, P);
for j = 1:numel(groups)
    r = member(:, j);
    ft = r & G.site == "Finger Tip";
    fd = r & G.site == "Finger Dorsal";
    N(end+1, :) = {"Table S7", groups(j) + ", number of participants", numel(unique(G.participant(r)))}; %#ok<AGROW>
    N(end+1, :) = {"Table S7", groups(j) + ", all sites, MAE (deg)", mean(abs(G.error(r)))}; %#ok<AGROW>
    N(end+1, :) = {"Table S7", groups(j) + ", all sites, Sw, OpenTone (deg)", within_sd(G.ss_opentone(r), G.n(r))}; %#ok<AGROW>
    N(end+1, :) = {"Table S7", groups(j) + ", all sites, Sw, DSM-4 (deg)", within_sd(G.ss_dsm4(r), G.n(r))}; %#ok<AGROW>
    N(end+1, :) = {"Table S7", groups(j) + ", Finger Tip, MAE (deg)", mean(abs(G.error(ft)))}; %#ok<AGROW>
    N(end+1, :) = {"Table S7", groups(j) + ", Finger Tip, Sw, OpenTone (deg)", within_sd(G.ss_opentone(ft), G.n(ft))}; %#ok<AGROW>
    N(end+1, :) = {"Table S7", groups(j) + ", Finger Dorsal, MAE (deg)", mean(abs(G.error(fd)))}; %#ok<AGROW>
    N(end+1, :) = {"Table S7", groups(j) + ", Finger Dorsal, Sw, OpenTone (deg)", within_sd(G.ss_opentone(fd), G.n(fd))}; %#ok<AGROW>
end

% Table S8: site-mean ITA minus that of the same participant's volar forearm, with the same device
vf = G(G.site == "Volar Forearm", :);
for s = ["Dorsal Forearm", "Dorsal Wrist", "Dorsal Hand", "Forehead"]
    x = G(G.site == s, :);
    [ok, i] = ismember(x.participant, vf.participant);
    x = x(ok, :);
    i = i(ok);
    dDsm = x.dsm4_ita - vf.dsm4_ita(i);
    dOt = x.opentone_ita - vf.opentone_ita(i);
    member = group_members(x.participant, P);
    for j = 1:numel(groups)
        N(end+1, :) = {"Table S8", "DSM-4, " + s + ", " + groups(j) + " (deg)", mean(dDsm(member(:, j)))}; %#ok<AGROW>
        N(end+1, :) = {"Table S8", "OpenTone, " + s + ", " + groups(j) + " (deg)", mean(dOt(member(:, j)))}; %#ok<AGROW>
    end
end
end

function member = group_members(participant, P)
% one column per group: female, male, aged 20-29, 30-39, 40-69
[~, i] = ismember(participant, P.participant);
sex = P.sex(i);
band = P.age_band(i);
member = [sex == "Female", sex == "Male", band == "20-29", band == "30-39", band == "40-69"];
end
