function x = t_quantile(p, v)
%T_QUANTILE  Quantile of Student's t distribution with v degrees of freedom.

q = p - 0.5;
if abs(q) < 0.25
    oneMinusZ = betaincinv(2 * abs(q), 0.5, v / 2);
    z = 1 - oneMinusZ;
else
    z = betaincinv(2 * abs(q), v / 2, 0.5, 'upper');
    oneMinusZ = 1 - z;
end
x = sign(q) * sqrt(v * oneMinusZ / z);
end
