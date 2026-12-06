function x = demo_voice(fs, dur, f0, fmtScale, seed, continuous)
%DEMO_VOICE  Synthetic "speech-like" signal used for testing without a mic.
%   Source-filter model of speech:
%     glottal pulse train at pitch f0 (with natural intonation)
%       -> vocal-tract resonances (formants of vowels a/e/i/o/u)
%       -> syllables with smooth on/off envelopes and short pauses.
%   Different people = different f0 and different formant scaling.
%   continuous = true -> almost no pauses (for the overlapping-speech demo).
if nargin < 5, seed = 1; end
if nargin < 6, continuous = false; end
set_seed(seed);
n = round(dur*fs); t = (0:n-1)'/fs;
vowels = [730 1090 2440; 530 1840 2480; 270 2290 3010; 570 840 2410; 300 870 2240];
bw = [80 100 120];
% pitch contour: slow intonation + small jitter
f0t = f0 * (1 + 0.08*sin(2*pi*0.7*t + 2*pi*rand) + 0.01*randn(n,1));
ph = cumsum(f0t/fs);
src = [0; diff(floor(ph))] > 0;            % one pulse per period
src = filter(1, [1 -0.95], double(src));   % glottal low-pass shaping
src = src - filter(1, [1 -0.999], src)*0.001;
x = zeros(n,1); pos = 1;
while pos < n
    sylLen = round((0.14 + 0.16*rand)*fs);
    idx = pos : min(n, pos+sylLen-1);
    v = vowels(randi(5),:) * fmtScale;
    seg = src(idx) + 0.02*randn(numel(idx),1);
    for k = 1:3
        r = exp(-pi*bw(k)/fs);
        seg = filter(1-r, [1 -2*r*cos(2*pi*v(k)/fs) r^2], seg);
    end
    env = sin(pi*(0:numel(idx)-1)'/numel(idx)).^0.6;
    x(idx) = seg .* env;
    if continuous
        gap = round(0.01*fs);
    elseif rand < 0.15
        gap = round((0.12 + 0.08*rand)*fs);   % short pause between words
    else
        gap = round((0.02 + 0.04*rand)*fs);
    end
    pos = pos + sylLen + gap;
end
x = x / max(abs(x)) * 0.8;
end
