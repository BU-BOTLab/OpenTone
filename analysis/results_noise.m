function N = results_noise(cycles, benchReadings, T, G, ccm)
%RESULTS_NOISE  Noise on the bench and on skin (Section 3.1).
%   Bench: a reading is the mean of five consecutive cycles, and SNR = mean / SD of the readings. Skin: the CV
%   (SD / mean) of the replicate readings of each site is pooled within each ITA category as a root mean square
%   weighted by the degrees of freedom, and SNR = 1 / pooled CV.

channels = ["red", "green", "blue"];
net = @(X) [X.on_r - X.off_r, X.on_g - X.off_g, X.on_b - X.off_b];
toReadings = @(x) squeeze(mean(reshape(x(1:floor(size(x, 1) / 5) * 5, :), 5, [], 3), 1));
readingsOf = @(phase) benchReadings{benchReadings.phase == phase, ["mean_r", "mean_g", "mean_b"]};
N = cell(0, 3);
item = "Noise";

% LED off, aperture covered
dark = cycles(cycles.phase == "covered_led_off" & cycles.mode == "cycle", :);
period = median(diff(dark.time_ms)) / 1000;
x = toReadings(net(dark));
sdDark = std(x, 0, 1);
blocks = 2 .^ (0:10);                                   % readings averaged per block,
blocks = blocks(floor(size(x, 1) ./ blocks) >= 8);      % with at least eight blocks
skinMedian = median([T.opentone_r T.opentone_g T.opentone_b], 1);
N(end+1, :) = {item, "Dark readings", size(x, 1)};
N(end+1, :) = {item, "Dark recording, duration (min)", (dark.time_ms(end) - dark.time_ms(1)) / 60000};
N(end+1, :) = {item, "Longest averaging time of the dark readings (s)", blocks(end) * 5 * period};
for c = 1:3
    N(end+1, :) = {item, "Dark noise per reading, " + channels(c) + " (counts)", sdDark(c)}; %#ok<AGROW>
    N(end+1, :) = {item, "Dark noise per reading, " + channels(c) + " (% of the median skin reading)", 100 * sdDark(c) / skinMedian(c)}; %#ok<AGROW>
end

% PTFE at nine LED drive settings
for drive = [250 500 750 1000 1200 1400 1600 1800 2000]
    x = toReadings(net(cycles(cycles.phase == "ptfe_drive_" + drive & cycles.mode == "cycle", :)));
    snr = mean(x, 1) ./ std(x, 0, 1);
    for c = 1:3
        N(end+1, :) = {item, "SNR on PTFE, LED drive " + drive + ", " + channels(c), snr(c)}; %#ok<AGROW>
    end
end

% drift on PTFE
r = benchReadings(benchReadings.phase == "ptfe_drift", :);
x = readingsOf("ptfe_drift");
hours = (r.time_ms - r.time_ms(1)) / 3.6e6;
N(end+1, :) = {item, "Drift recording, readings", size(x, 1)};
N(end+1, :) = {item, "Drift recording, duration (min)", 60 * hours(end)};
for c = 1:3
    p = polyfit(hours, x(:, c), 1);
    N(end+1, :) = {item, "Change of the PTFE signal, " + channels(c) + " (% per hour)", 100 * p(1) / mean(x(:, c))}; %#ok<AGROW>
end

% placement
phases = ["ptfe_stationary", "ptfe_lifted", "velvet_stationary", "velvet_lifted"];
labels = ["PTFE, stationary", "PTFE, lifted", "black velvet, stationary", "black velvet, lifted"];
for k = 1:4
    x = readingsOf(phases(k));
    snr = mean(x, 1) ./ std(x, 0, 1);
    for c = 1:3
        N(end+1, :) = {item, "SNR on " + labels(k) + ", " + channels(c), snr(c)}; %#ok<AGROW>
    end
    if k == 1
        ptfeSnr = snr;
    end
end

% skin, by ITA category of the site
[~, catNames] = ita_category(0);
category = ita_category(G.dsm4_ita);
values = {[T.opentone_r T.opentone_g T.opentone_b], [T.normalized_r T.normalized_g T.normalized_b] * ccm, ...
          [T.dsm4_x T.dsm4_y T.dsm4_z]};
names = ["OpenTone, " + channels; "OpenTone, calibrated " + ["X", "Y", "Z"]; "DSM-4, " + ["X", "Y", "Z"]];
for v = 1:3
    for c = 1:3
        cv = splitapply(@(y) std(y) / mean(y), values{v}(:, c), T.g);
        pooled = @(in) 1 / sqrt(sum((G.n(in) - 1) .* cv(in) .^ 2) / sum(G.n(in) - 1));
        N(end+1, :) = {item, "SNR on skin, all sites, " + names(v, c), pooled(true(size(cv)))}; %#ok<AGROW>
        if v == 1
            N(end+1, :) = {item, "SNR on PTFE, stationary, over SNR on skin, all sites, " + channels(c), ptfeSnr(c) / pooled(true(size(cv)))}; %#ok<AGROW>
            for k = 1:6
                N(end+1, :) = {item, "SNR on skin, " + catNames(k) + " sites, " + names(v, c), pooled(category == k)}; %#ok<AGROW>
            end
        end
    end
end
end
