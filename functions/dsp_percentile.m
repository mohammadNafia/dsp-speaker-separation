function v = dsp_percentile(x, p)
%DSP_PERCENTILE  p-th percentile (0..100) without the Statistics Toolbox.
x = sort(x(:));
x = x(~isnan(x));
if isempty(x), v = NaN; return; end
k = 1 + (length(x)-1)*p/100;
lo = floor(k); hi = ceil(k);
v = x(lo) + (k-lo)*(x(hi)-x(lo));
end
