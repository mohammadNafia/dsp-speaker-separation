function [P_dB, t, f] = dsp_spectrogram(x, fs, N, hop)
%DSP_SPECTROGRAM  Power spectrogram in dB (from our own STFT).
if nargin < 3, N = 512; end
if nargin < 4, hop = N/4; end
[S, info] = dsp_stft(x, N, hop);
P_dB = 10*log10(abs(S).^2 + 1e-12);
t = ((0:size(S,2)-1)*hop - info.pad + N/2) / fs;
f = (0:N/2)' * fs / N;
end
