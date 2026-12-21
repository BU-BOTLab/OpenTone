function run_analysis(outFolder)
%RUN_ANALYSIS  Compute the numbers of the paper from the files in the data folder.
%   run_analysis writes results/numbers.csv in this folder; run_analysis(folder) writes it to that folder.
%   Each row of numbers.csv is one number: the part of the paper it belongs to, what it is, and its value.

here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'functions'));
dataFolder = fullfile(fileparts(here), 'data');
if nargin < 1
    outFolder = fullfile(here, 'results');
end
if ~isfolder(outFolder)
    mkdir(outFolder);
end

% settings
cfg.sites = ["Dorsal Wrist", "Volar Wrist", "Dorsal Forearm", "Volar Forearm", "Dorsal Hand", "Finger Tip", ...
             "Finger Dorsal", "Forehead"];
cfg.darkLimit = -30;            % degrees; a site at or below it is Dark
cfg.nFolds = 5;                 % cross-validation by participant
cfg.nRepeats = 20;              % fold assignments; the first is reported
cfg.foldSeed = 20261014;        % repeat r uses foldSeed + r
cfg.nBootstrap = 2000;          % participant bootstrap
cfg.bootstrapSeed = 20261015;
cfg.sizes = [2 3 4 5 6 8 10 12 15 20 30 40 60 80];   % Figure 5: calibration participants per fold
cfg.nDraws = 200;               % random groups of each size, and in Table S3
cfg.sizeSeed = 20261024;        % size i of variant v uses sizeSeed + 1000 v + i (all participants: i = 15)
cfg.plateauTol = 0.1;           % degrees
cfg.designN = 10;               % Table S3: calibration participants per fold
cfg.designSeeds = [20281129 20281229 20281329 20281429 20281529];   % Table S3 (a, b), in the order of its rows
cfg.sitesPer = [1 3 8];         % Table S3 (c): sites per participant
cfg.sitesSeed = 20301028;       % Table S3 (c)

% data
readings = read_csv(fullfile(dataFolder, 'readings.csv'), ["participant", "site"]);
participants = read_csv(fullfile(dataFolder, 'participants.csv'), ...
    ["participant", "sex", "age_band", "race", "ethnicity", "fitzpatrick_part1_type"]);
ages = read_csv(fullfile(dataFolder, 'ages.csv'), strings(0));
operatorOpentone = read_csv(fullfile(dataFolder, 'operator_opentone.csv'), ["unit", "block", "site"]);
operatorDsm4 = read_csv(fullfile(dataFolder, 'operator_dsm4.csv'), "site");
benchCycles = read_csv(fullfile(dataFolder, 'bench_cycles.csv'), ["phase", "mode"]);
benchReadings = read_csv(fullfile(dataFolder, 'bench_readings.csv'), "phase");

% readings with both devices, and their sites
T = readings(~isnan(readings.dsm4_ita), :);
[G, g] = site_means(T, ["normalized_r", "normalized_g", "normalized_b", "dsm4_x", "dsm4_y", "dsm4_z", "dsm4_ita"]);
T.g = g;

% calibration; from here on, OpenTone ITA is that of the CCM, cross-validated
[calibration, cal] = results_calibration(T, G, cfg);
T.opentone_ita = cal.ita;
G.opentone_ita = splitapply(@mean, T.opentone_ita, g);
G.error = G.opentone_ita - G.dsm4_ita;
G.category = ita_category(G.dsm4_ita);
G.opentone_category = ita_category(G.opentone_ita);
G.ss_dsm4 = splitapply(@(x) sum((x - mean(x)) .^ 2), T.dsm4_ita, g);
G.ss_opentone = splitapply(@(x) sum((x - mean(x)) .^ 2), T.opentone_ita, g);

N = [results_cohort(readings, T, G, participants, ages, cfg)
     results_noise(benchCycles, benchReadings, T, G, cal.ccm)
     calibration
     results_calibration_size(T, G, cal, cfg)
     results_agreement(G, cfg)
     results_fitzpatrick(G, participants, cfg)
     results_repeatability(G, participants, cfg)
     results_operators(operatorOpentone, operatorDsm4, cal.ccm)];
numbers = table(string(N(:, 1)), string(N(:, 2)), cell2mat(N(:, 3)), 'VariableNames', {'item', 'quantity', 'value'});
writetable(numbers, fullfile(outFolder, 'numbers.csv'));
fprintf('%d numbers written to %s\n', height(numbers), fullfile(outFolder, 'numbers.csv'));
end
