function x = f_quantile(p, v1, v2)
%F_QUANTILE  Quantile of the F distribution with v1 and v2 degrees of freedom.

if p > betainc(0.5, v1 / 2, v2 / 2)
    z = betaincinv(p, v2 / 2, v1 / 2, 'upper');
    t = (1 - z) / z;
else
    z = betaincinv(p, v1 / 2, v2 / 2);
    t = z / (1 - z);
end
x = t * v2 / v1;
end
