function N = results_cohort(readings, T, G, P, ages, cfg)
%RESULTS_COHORT  The participants and their sites (Sections 2.3, 2.4, 2.7 and 3.2, Table 1).

[~, catNames] = ita_category(0);
G.category = ita_category(G.dsm4_ita);
[gp, parts] = findgroups(G.participant);
nParts = numel(parts);
N = cell(0, 3);

item = "Cohort";
N(end+1, :) = {item, "Readings", height(readings)};
N(end+1, :) = {item, "Readings with a DSM-4 reading", height(T)};
N(end+1, :) = {item, "Participants", nParts};
N(end+1, :) = {item, "Sites measured", height(G)};
N(end+1, :) = {item, "Sites possible", nParts * numel(cfg.sites)};
N(end+1, :) = {item, "Participants with fewer than eight sites measured", sum(accumarray(gp, 1) < numel(cfg.sites))};
N(end+1, :) = {item, "Sites with two readings", sum(G.n == 2)};
pm = splitapply(@mean, G.dsm4_ita, gp);
N(end+1, :) = {item, "Participant-mean DSM-4 ITA, lowest (deg)", min(pm)};
N(end+1, :) = {item, "Participant-mean DSM-4 ITA, highest (deg)", max(pm)};
dark = splitapply(@min, G.dsm4_ita, gp) <= cfg.darkLimit;
N(end+1, :) = {item, "Participants with a Dark site", sum(dark)};
N(end+1, :) = {item, "Participants without a Dark site", sum(~dark)};
fh = G.site == "Forehead";
N(end+1, :) = {item, "Forehead, lowest site-mean DSM-4 ITA (deg)", min(G.dsm4_ita(fh))};
N(end+1, :) = {item, "Forehead sites at or below -50 deg", sum(G.dsm4_ita(fh) <= -50)};

% DSM-4 L*a*b* computed from its own XYZ
[~, lab] = xyz_to_ita([T.dsm4_x T.dsm4_y T.dsm4_z]);
diffs = max(abs(lab - [T.dsm4_l T.dsm4_a T.dsm4_b]), [], 1);
N(end+1, :) = {item, "DSM-4 L* computed from its XYZ, largest difference from its L*", diffs(1)};
N(end+1, :) = {item, "DSM-4 a* computed from its XYZ, largest difference from its a*", diffs(2)};
N(end+1, :) = {item, "DSM-4 b* computed from its XYZ, largest difference from its b*", diffs(3)};

% time from a reading to its references
for ref = ["white", "dark"]
    minutes = abs(T.(ref + "_offset_s")) / 60;
    N(end+1, :) = {item, "Time from a reading to its " + ref + " reference, median (min)", median(minutes)}; %#ok<AGROW>
    N(end+1, :) = {item, "Time from a reading to its " + ref + " reference, more than 30 min (% of readings)", 100 * mean(minutes > 30)}; %#ok<AGROW>
    N(end+1, :) = {item, "Time from a reading to its " + ref + " reference, maximum (min)", max(minutes)}; %#ok<AGROW>
end

% Table 1
item = "Table 1";
pct = @(k) 100 * k / height(P);
N(end+1, :) = {item, "Participants", height(P)};
for s = ["Female", "Male"]
    N(end+1, :) = {item, "Sex: " + s, sum(P.sex == s)}; %#ok<AGROW>
    N(end+1, :) = {item, "Sex: " + s + " (%)", pct(sum(P.sex == s))}; %#ok<AGROW>
end
a = ages.age_years(~isnan(ages.age_years));
N(end+1, :) = {item, "Age, participants who reported it", numel(a)};
N(end+1, :) = {item, "Age, mean (years)", mean(a)};
N(end+1, :) = {item, "Age, SD (years)", std(a)};
N(end+1, :) = {item, "Age, lowest (years)", min(a)};
N(end+1, :) = {item, "Age, highest (years)", max(a)};
for s = ["Hispanic/Latino", "Non-Hispanic/Latino"]
    N(end+1, :) = {item, "Ethnicity: " + s, sum(P.ethnicity == s)}; %#ok<AGROW>
    N(end+1, :) = {item, "Ethnicity: " + s + " (%)", pct(sum(P.ethnicity == s))}; %#ok<AGROW>
end
options = ["White", "Black/African-American", "White Hispanic", "Non-white Hispanic", "East Asian", "South Asian", ...
           "Middle Eastern", "Native Hawaiian/Pacific Islander", "American Indian/Alaska Native", "Other"];
several = contains(P.race, ";");
for s = options
    k = sum(~several & P.race == s);
    N(end+1, :) = {item, "Race: " + s, k}; %#ok<AGROW>
    N(end+1, :) = {item, "Race: " + s + " (%)", pct(k)}; %#ok<AGROW>
end
N(end+1, :) = {item, "Race: more than one", sum(several)};
N(end+1, :) = {item, "Race: more than one (%)", pct(sum(several))};
N(end+1, :) = {item, "Measured sites", height(G)};
for c = 1:6
    N(end+1, :) = {item, "Measured sites, " + catNames(c), sum(G.category == c)}; %#ok<AGROW>
end
end
