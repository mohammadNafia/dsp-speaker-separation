function s = dsp_snr(ref, est)
%DSP_SNR  SNR (dB) of an estimate relative to a clean reference.
%   The estimate is first scaled by the least-squares gain so that a pure
%   volume change is not counted as error.
ref = ref(:); est = est(:);
n = min(length(ref), length(est)); ref = ref(1:n); est = est(1:n);
a = (est' * ref) / max(est' * est, eps);
err = ref - a*est;
s = 10*log10(sum(ref.^2) / max(sum(err.^2), eps));
end
