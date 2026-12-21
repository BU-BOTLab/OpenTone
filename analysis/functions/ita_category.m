function [category, names] = ita_category(ita)
%ITA_CATEGORY  ITA category, 1 to 6: Dark, Brown, Tan, Intermediate, Light, Very light.
%   Limits in degrees: Dark <= -30 < Brown <= 10 < Tan <= 28 < Intermediate <= 41 < Light <= 55 < Very light.

names = ["Dark", "Brown", "Tan", "Intermediate", "Light", "Very light"];
category = discretize(ita, [-Inf -30 10 28 41 55 Inf], 'IncludedEdge', 'right');
end
