function [y, info] = dsp_denoise(x, fs, opts)
%DSP_DENOISE  Noise reduction in two stages:
%   Stage 1 - Band-pass FIR filter (80..4000 Hz): removes everything outside
%             the speech band (50 Hz hum, low rumble, high hiss).
%             (Telephone band is 300-3400 Hz; we keep down to 80 Hz so the
%              fundamental frequency of male voices survives for pitch.)
%   Stage 2 - Spectral subtraction (Boll 1979, Berouti 1979):
%             1) STFT of the signal (DFT of short frames).
%             2) Estimate the noise power spectrum from the quietest frames
%                (frames with no speech = noise only).
%             3) For each frame/bin: |Y|^2 = |X|^2 - alpha*|N|^2  (never
%                below beta*|X|^2), keep the original phase.
%             4) Inverse STFT back to time.
if nargin < 3, opts = struct(); end
band   = get_opt(opts, 'band',   [80 4000]);
N      = get_opt(opts, 'N',      512);
hop    = get_opt(opts, 'hop',    N/2);
beta   = get_opt(opts, 'beta',   0.02);
noiseP = get_opt(opts, 'noisePercent', 15);
noisePSD = get_opt(opts, 'noisePSD', []);

x = x(:);
band(2) = min(band(2), 0.45*fs);
h = dsp_fir('band', band, fs, 512);
xb = dsp_filter(h, x);

[S, si] = dsp_stft(xb, N, hop);
P = abs(S).^2;
E = sum(P, 1);
if isempty(noisePSD)
    [~, order] = sort(E);
    nNoise = max(5, round(numel(E)*noiseP/100));
    noisePSD = mean(P(:, order(1:nNoise)), 2);
end

% Over-subtraction factor depends on the frame SNR (Berouti):
% low SNR frame -> subtract more, high SNR frame -> subtract less.
segSNR = 10*log10(E ./ sum(noisePSD) + eps);
alpha  = min(max(4 - 3*segSNR/20, 1), 5);

G = 1 - (noisePSD * alpha) ./ max(P, eps);
G = max(G, beta);
% Smooth the gain across neighbouring frequency bins to reduce
% "musical noise" (isolated random spectral peaks).
G = conv2(G, ones(3,1)/3, 'same');
G = sqrt(G);                      % gain applied to magnitude, not power
Y = G .* S;                       % phase of the noisy signal is kept
y = dsp_istft(Y, si);

info = struct('bandpassed', xb, 'noisePSD', noisePSD, 'gain', G, ...
              'alpha', alpha, 'f', (0:N/2)'*fs/N);
end
