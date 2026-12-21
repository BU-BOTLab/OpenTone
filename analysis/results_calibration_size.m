function N = results_calibration_size(T, G, cal, cfg)
%RESULTS_CALIBRATION_SIZE  Calibrations fitted to fewer participants (Figure 5, Table S3).
%   In each fold of the reported cross-validation, the calibration participants are drawn from the training
%   participants of that fold only, and the calibration is tested on the participants of the fold.

methods = ["ccm", "poly2", "rootpoly2"];
names = ["CCM", "Second-order polynomial", "Second-order root-polynomial"];
[~, catNames] = ita_category(0);
K = cfg.nFolds;
nM = numel(methods);
fold = cal.fold;
isDarkP = cal.isDark;
sitesOf = arrayfun(@(p) find(G.participant == p), cal.parts, 'UniformOutput', false);
category = ita_category(G.dsm4_ita);
darkSite = category == 1;
veryLightSite = category == 6;

X.terms = cell(1, nM);
X.termsT = cell(1, nM);
for m = 1:nM
    X.terms{m} = calibration_terms(methods(m), G.normalized_r, G.normalized_g, G.normalized_b);
    X.termsT{m} = calibration_terms(methods(m), T.normalized_r, T.normalized_g, T.normalized_b);
end
X.xyz = [G.dsm4_x G.dsm4_y G.dsm4_z];
X.g = T.g;
X.n = G.n;
X.dsm = G.dsm4_ita;
X.test = arrayfun(@(k) find(ismember(T.participant, cal.parts(fold == k))), 1:K, 'UniformOutput', false);
% With few sites a fit can be exactly determined or rank deficient (the second-order polynomial has 10 terms);
% such fits are kept, and their warnings are not shown.
w = warning;
warning('off', 'MATLAB:rankDeficientMatrix');
warning('off', 'MATLAB:singularMatrix');
warning('off', 'MATLAB:nearlySingularMatrix');
restore = onCleanup(@() warning(w));

N = cell(0, 3);

% Figure 5: groups of 2 to 80 participants, and all training participants
sizes = [cfg.sizes, Inf];
variants = ["", ", without dark-skinned participants"];
for v = 1:2
    pool = arrayfun(@(k) find(fold ~= k & ~(v == 2 & isDarkP)), 1:K, 'UniformOutput', false);
    medMAE = zeros(numel(sizes), nM);
    for i = 1:numel(sizes)
        s = RandStream('mt19937ar', 'Seed', cfg.sizeSeed + 1000 * v + i);
        nDraws = cfg.nDraws;
        if isinf(sizes(i)), nDraws = 1; end
        err = zeros(nDraws, nM, 2);
        for b = 1:nDraws
            train = cell(1, K);
            for k = 1:K
                pick = pool{k};
                if ~isinf(sizes(i))
                    pick = pick(randperm(s, numel(pick), sizes(i)));
                end
                train{k} = vertcat(sitesOf{pick});
            end
            E = test_errors(train, X);
            err(b, :, 1) = mean(abs(E), 1);
            err(b, :, 2) = sqrt(mean(E .^ 2, 1));
        end
        med = median(err, 1);
        medMAE(i, :) = med(1, :, 1);
        if isinf(sizes(i)), n = "all training participants"; else, n = sizes(i) + " participants"; end
        for m = 1:nM
            N(end+1, :) = {"Figure 5", names(m) + variants(v) + ", median MAE, " + n + " (deg)", med(1, m, 1)}; %#ok<AGROW>
            N(end+1, :) = {"Figure 5", names(m) + variants(v) + ", median RMSE, " + n + " (deg)", med(1, m, 2)}; %#ok<AGROW>
        end
    end
    for m = 1:nM
        within = find(medMAE(1:end-1, m) <= medMAE(end, m) + cfg.plateauTol, 1);
        N(end+1, :) = {"Figure 5", names(m) + variants(v) + ", fewest participants with a median MAE within 0.1 deg of all", sizes(within)}; %#ok<AGROW>
    end
end

% Table S3 (a, b): 10 participants chosen in five ways
pool0 = arrayfun(@(k) find(fold ~= k), 1:K, 'UniformOutput', false);
pITA = cellfun(@(g) mean(G.dsm4_ita(g)), sitesOf);
designs = ["Random", "Even across ITA", "No dark-skinned", "Light only", "Tan only"];
n = cfg.designN;
for d = 1:numel(designs)
    switch designs(d)
        case "No dark-skinned", pools = cellfun(@(p) p(~isDarkP(p)), pool0, 'UniformOutput', false);
        case "Light only",      pools = cellfun(@(p) p(pITA(p) > 28), pool0, 'UniformOutput', false);
        case "Tan only",        pools = cellfun(@(p) p(pITA(p) > 10 & pITA(p) <= 28), pool0, 'UniformOutput', false);
        otherwise,              pools = pool0;
    end
    s = RandStream('mt19937ar', 'Seed', cfg.designSeeds(d));
    R = nan(cfg.nDraws, nM, 9);
    for b = 1:cfg.nDraws
        train = cell(1, K);
        for k = 1:K
            pk = pools{k};
            if designs(d) == "Even across ITA"
                pick = even_pick(pk, pITA(pk), n, s);
            else
                pick = pk(randperm(s, numel(pk), n));
            end
            train{k} = vertcat(sitesOf{pick});
        end
        E = test_errors(train, X);
        for m = 1:nM
            e = E(:, m);
            R(b, m, :) = [mean(abs(e)), mean(abs(e(darkSite))), mean(abs(e(veryLightSite))), ...
                accumarray(category, e, [6 1], @mean, NaN)'];
        end
    end
    med = squeeze(median(R, 1));
    for m = 1:nM
        N(end+1, :) = {"Table S3", "(a) " + designs(d) + ", all sites, " + names(m) + " (deg)", med(m, 1)}; %#ok<AGROW>
        N(end+1, :) = {"Table S3", "(a) " + designs(d) + ", Dark sites, " + names(m) + " (deg)", med(m, 2)}; %#ok<AGROW>
        N(end+1, :) = {"Table S3", "(a) " + designs(d) + ", Very light sites, " + names(m) + " (deg)", med(m, 3)}; %#ok<AGROW>
    end
    for c = 1:6
        N(end+1, :) = {"Table S3", "(b) " + designs(d) + ", " + catNames(c) + " sites, CCM bias (deg)", med(1, 3 + c)}; %#ok<AGROW>
    end
end

% Table S3 (c): 10 participants, each with 1, 3 or 8 of their sites
s = RandStream('mt19937ar', 'Seed', cfg.sitesSeed);
R = nan(cfg.nDraws, numel(cfg.sitesPer), nM, 3);
for b = 1:cfg.nDraws
    pick = cell(1, K);
    for k = 1:K
        pk = pool0{k};
        pick{k} = pk(randperm(s, numel(pk), n));
    end
    for j = 1:numel(cfg.sitesPer)
        train = cell(1, K);
        for k = 1:K
            some = arrayfun(@(p) sitesOf{p}(randperm(s, numel(sitesOf{p}), min(cfg.sitesPer(j), numel(sitesOf{p})))), ...
                pick{k}, 'UniformOutput', false);
            train{k} = vertcat(some{:});
        end
        E = test_errors(train, X);
        for m = 1:nM
            e = E(:, m);
            R(b, j, m, :) = [mean(abs(e)), mean(abs(e(darkSite))), mean(abs(e(veryLightSite)))];
        end
    end
end
med = median(R, 1);
for j = 1:numel(cfg.sitesPer)
    for m = 1:nM
        label = "(c) " + cfg.sitesPer(j) + " sites per participant, ";
        if cfg.sitesPer(j) == 1
            label = "(c) 1 site per participant, ";
        end
        N(end+1, :) = {"Table S3", label + "all sites, " + names(m) + " (deg)", med(1, j, m, 1)}; %#ok<AGROW>
        N(end+1, :) = {"Table S3", label + "Dark sites, " + names(m) + " (deg)", med(1, j, m, 2)}; %#ok<AGROW>
        N(end+1, :) = {"Table S3", label + "Very light sites, " + names(m) + " (deg)", med(1, j, m, 3)}; %#ok<AGROW>
    end
end
end

function E = test_errors(train, X)
% site errors (OpenTone minus DSM-4 site-mean ITA) when fold k is calibrated on the sites train{k}
nM = numel(X.terms);
pred = nan(numel(X.g), nM);
for k = 1:numel(train)
    for m = 1:nM
        M = X.terms{m}(train{k}, :) \ X.xyz(train{k}, :);
        pred(X.test{k}, m) = xyz_to_ita(X.termsT{m}(X.test{k}, :) * M);
    end
end
E = zeros(numel(X.dsm), nM);
for m = 1:nM
    E(:, m) = accumarray(X.g, pred(:, m)) ./ X.n - X.dsm;
end
end

function pick = even_pick(pk, v, n, s)
% one participant from each of n equal intervals of participant-mean ITA; empty intervals are made up at random
edges = linspace(min(v), max(v), n + 1);
bin = discretize(v, edges);
pick = [];
for j = 1:n
    c = find(bin == j);
    if ~isempty(c)
        pick(end+1) = c(randi(s, numel(c))); %#ok<AGROW>
    end
end
rest = setdiff(1:numel(pk), pick);
pick = [pick, rest(randperm(s, numel(rest), n - numel(pick)))];
pick = pk(pick);
end
