function [N, cal] = results_calibration(T, G, cfg)
%RESULTS_CALIBRATION  The four calibrations compared by cross-validation, the final CCM, and its spread
%   over the cross-validation fits (Sections 2.4 and 3.3, Figure 4, Tables S1 and S2).
%   Every calibration is a least-squares fit to site means and predicts every reading.

methods = ["ccm", "poly2", "rootpoly2", "poly1"];
names = ["CCM", "Second-order polynomial", "Second-order root-polynomial", "First-order polynomial"];
[~, catNames] = ita_category(0);
nM = numel(methods);
K = cfg.nFolds;
nT = height(T);
G.category = ita_category(G.dsm4_ita);

% participants, labelled by the category of their darkest site
[gp, parts] = findgroups(G.participant);
darkest = splitapply(@min, G.dsm4_ita, gp);
label = ita_category(darkest);
isDark = darkest <= cfg.darkLimit;

% cross-validation by participant, repeated with new folds
maeByRepeat = zeros(cfg.nRepeats, nM);
ccmFits = zeros(3, 3, cfg.nRepeats * K);
nTrain = zeros(cfg.nRepeats * K, 1);
for r = 1:cfg.nRepeats
    fold = stratified_folds(label, K, cfg.foldSeed + r);
    p = nan(nT, nM);
    for k = 1:K
        train = ismember(G.participant, parts(fold ~= k));
        test = ismember(T.participant, parts(fold == k));
        for m = 1:nM
            M = fit_calibration(methods(m), G(train, :));
            p(test, m) = predict_ita(methods(m), M, T(test, :));
            if m == 1
                ccmFits(:, :, (r - 1) * K + k) = M;
            end
        end
        nTrain((r - 1) * K + k) = sum(fold ~= k);
    end
    for m = 1:nM
        maeByRepeat(r, m) = mean(abs(site_error(p(:, m), T, G)));
    end
    if r == 1
        pred = p;
        fold1 = fold;
    end
end

% one fit to the participants without a Dark site, tested at the Dark sites
dark = G.category == 1;
stressError = nan(height(G), nM);
train = ~ismember(G.participant, parts(isDark));
for m = 1:nM
    M = fit_calibration(methods(m), G(train, :));
    stressError(:, m) = site_error(predict_ita(methods(m), M, T), T, G);
end

% final CCM, fitted to all participants, and the spread of the cross-validation fits
ccm = fit_calibration("ccm", G);
sdPercent = 100 * std(ccmFits, 0, 3) ./ abs(ccm);
itaFits = zeros(nT, size(ccmFits, 3));
for f = 1:size(ccmFits, 3)
    itaFits(:, f) = predict_ita("ccm", ccmFits(:, :, f), T);
end
spread = max(itaFits, [], 2) - min(itaFits, [], 2);

N = cell(0, 3);
item = "Calibration";
N(end+1, :) = {item, "Cross-validation fits of each calibration", size(ccmFits, 3)};
N(end+1, :) = {item, "Participants in a cross-validation fit, fewest", min(nTrain)};
N(end+1, :) = {item, "Participants in a cross-validation fit, most", max(nTrain)};
for m = 1:nM
    e = site_error(pred(:, m), T, G);
    N(end+1, :) = {item, names(m) + ", MAE (deg)", mean(abs(e))};
    N(end+1, :) = {item, names(m) + ", RMSE (deg)", sqrt(mean(e .^ 2))};
    N(end+1, :) = {item, names(m) + ", bias (deg)", mean(e)};
    N(end+1, :) = {item, names(m) + ", MAE, lowest of the 20 repeats (deg)", min(maeByRepeat(:, m))};
    N(end+1, :) = {item, names(m) + ", MAE, highest of the 20 repeats (deg)", max(maeByRepeat(:, m))};
    N(end+1, :) = {item, names(m) + ", MAE at Dark sites (deg)", mean(abs(e(dark)))};
    N(end+1, :) = {item, names(m) + ", MAE at Dark sites, calibrated without dark-skinned participants (deg)", ...
        mean(abs(stressError(dark, m)))};
    for c = 1:6
        N(end+1, :) = {item, names(m) + ", bias at " + catNames(c) + " sites (deg)", mean(e(G.category == c))};
    end
end

% Figure 4: 95% intervals of the three main calibrations
for m = 1:3
    e = site_error(pred(:, m), T, G);
    sets = {e, G.participant, "MAE"; e(dark), G.participant(dark), "MAE at Dark sites"; ...
            stressError(dark, m), G.participant(dark), "MAE at Dark sites, calibrated without dark-skinned participants"};
    for k = 1:3
        x = sets{k, 1};
        ci = bootstrap_ci(@(i, ~) mean(abs(x(i))), sets{k, 2}, cfg.nBootstrap, cfg.bootstrapSeed);
        N(end+1, :) = {"Figure 4", names(m) + ", " + sets{k, 3} + ", 95% CI lower (deg)", ci(1)}; %#ok<AGROW>
        N(end+1, :) = {"Figure 4", names(m) + ", " + sets{k, 3} + ", 95% CI upper (deg)", ci(2)}; %#ok<AGROW>
    end
    for c = 1:6
        r = G.category == c;
        x = e(r);
        ci = bootstrap_ci(@(i, ~) mean(x(i)), G.participant(r), cfg.nBootstrap, cfg.bootstrapSeed + c);
        N(end+1, :) = {"Figure 4", names(m) + ", bias at " + catNames(c) + " sites, 95% CI lower (deg)", ci(1)}; %#ok<AGROW>
        N(end+1, :) = {"Figure 4", names(m) + ", bias at " + catNames(c) + " sites, 95% CI upper (deg)", ci(2)}; %#ok<AGROW>
    end
end
N(end+1, :) = {item, "CCM coefficients, SD over the cross-validation fits, lowest (% of final value)", min(sdPercent, [], 'all')};
N(end+1, :) = {item, "CCM coefficients, SD over the cross-validation fits, median (% of final value)", median(sdPercent, 'all')};
N(end+1, :) = {item, "CCM coefficients, SD over the cross-validation fits, highest (% of final value)", max(sdPercent, [], 'all')};
N(end+1, :) = {item, "ITA of a reading, highest minus lowest over the CCM fits, median (deg)", median(spread)};
N(end+1, :) = {item, "ITA of a reading, highest minus lowest over the CCM fits, 95th percentile (deg)", prctile(spread, 95)};
N(end+1, :) = {item, "ITA of a reading, highest minus lowest over the CCM fits, maximum (deg)", max(spread)};

item = "Table S1";
rgb = ["R", "G", "B"];
xyz = ["X", "Y", "Z"];
for j = 1:3
    for i = 1:3
        N(end+1, :) = {item, xyz(j) + ", coefficient of " + rgb(i), ccm(i, j)};
    end
end

cal.ita = pred(:, 1);
cal.ccm = ccm;
cal.parts = parts;
cal.fold = fold1;
cal.isDark = isDark;
end

function M = fit_calibration(method, G)
M = calibration_terms(method, G.normalized_r, G.normalized_g, G.normalized_b) \ [G.dsm4_x G.dsm4_y G.dsm4_z];
end

function ita = predict_ita(method, M, T)
ita = xyz_to_ita(calibration_terms(method, T.normalized_r, T.normalized_g, T.normalized_b) * M);
end

function e = site_error(ita, T, G)
% site mean of the predicted ITA minus that of the DSM-4
e = splitapply(@mean, ita, T.g) - G.dsm4_ita;
end
