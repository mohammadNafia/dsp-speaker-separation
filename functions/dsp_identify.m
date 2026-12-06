function [id, conf, d] = dsp_identify(v, model)
%DSP_IDENTIFY  Which enrolled person does this fingerprint belong to?
%   Weighted, normalised (Mahalanobis-like) distance to every person's mean
%   fingerprint; the closest one wins. conf = how clear the decision is.
d = zeros(1, model.n);
for s = 1:model.n
    diffv = (v - model.mu(s,:)) ./ model.sd;
    w = model.w;
    if isnan(v(1)), diffv(1) = 0; w(1) = 0; end   % unvoiced: no pitch
    d(s) = sqrt(sum(w .* diffv.^2) / sum(w));
end
[~, id] = min(d);
p = exp(-d.^2); p = p / sum(p);
conf = p(id);
end
