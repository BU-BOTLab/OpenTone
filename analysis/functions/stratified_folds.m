function fold = stratified_folds(label, K, seed)
%STRATIFIED_FOLDS  Assign participants to K folds, balanced on a label.
%   Labels are taken in ascending order. Within a label the participants are put in random order and dealt to
%   folds 1, 2, ..., K, 1, 2, ...; the dealing continues from one label to the next.

s = RandStream('mt19937ar', 'Seed', seed);
fold = zeros(numel(label), 1);
pos = 0;
for c = unique(label(:))'
    members = find(label == c);
    members = members(randperm(s, numel(members)));
    for i = members(:)'
        fold(i) = mod(pos, K) + 1;
        pos = pos + 1;
    end
end
end
