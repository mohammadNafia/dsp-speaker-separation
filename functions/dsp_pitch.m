function [f0med, f0, t] = dsp_pitch(x, fs)
%DSP_PITCH  Fundamental frequency (pitch) by the autocorrelation method.
%   For a voiced (periodic) frame, the autocorrelation r[k] has a strong peak
%   at lag k = T0 (one period). Pitch f0 = fs / T0.
%   We search lags corresponding to 70..400 Hz (human voice range) and keep
%   the frame only if the normalised peak r[T0]/r[0] > 0.45 (clearly periodic).
%   The autocorrelation is computed through the DFT:  r = IFFT(|FFT(x)|^2).
x = x(:);
fl = round(0.040*fs); hop = round(0.010*fs);
nF = max(0, floor((length(x)-fl)/hop) + 1);
f0 = nan(nF,1); t = ((0:nF-1)*hop + fl/2)'/fs;
lagMin = floor(fs/400); lagMax = ceil(fs/70);
nfft = 2^nextpow2(2*fl);
w = dsp_hann(fl);
eAll = zeros(nF,1);
for k = 1:nF
    fr = x((k-1)*hop + (1:fl));
    eAll(k) = mean(fr.^2);
end
eThr = 0.05 * dsp_percentile(eAll, 90);
for k = 1:nF
    if eAll(k) < eThr, continue; end
    fr = x((k-1)*hop + (1:fl));
    fr = (fr - mean(fr)) .* w;
    r = real(ifft(abs(fft(fr, nfft)).^2));
    r = r / max(r(1), eps);
    seg = r(lagMin+1 : lagMax+1);
    [pk, i] = max(seg);
    if pk > 0.45
        lag = lagMin + i - 1;
        % parabolic interpolation around the peak for sub-sample accuracy
        if i > 1 && i < numel(seg)
            a = seg(i-1); b = seg(i); c = seg(i+1);
            den = a - 2*b + c;
            if den ~= 0, lag = lag + 0.5*(a - c)/den; end
        end
        f0(k) = fs / lag;
    end
end
v = f0(~isnan(f0));
if isempty(v), f0med = NaN; else, f0med = median(v); end
end
