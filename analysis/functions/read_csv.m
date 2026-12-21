function T = read_csv(file, textColumns)
%READ_CSV  Read a data file: the named columns as text, all others as numbers.
%   An empty text cell is read as "". An empty number is read as NaN.

opts = detectImportOptions(file, 'Delimiter', ',', 'VariableNamingRule', 'preserve');
opts = setvartype(opts, opts.VariableNames, 'double');
if ~isempty(textColumns)
    opts = setvartype(opts, cellstr(textColumns), 'string');
end
T = readtable(file, opts);
for c = string(textColumns)
    x = T.(c);
    x(ismissing(x)) = "";
    T.(c) = x;
end
end
