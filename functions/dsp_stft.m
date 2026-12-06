function [S, info] = dsp_stft(x, N, hop)
%DSP_STFT  Short-Time Fourier Transform written from scratch.
%   Splits x into overlapping frames of N samples (step = hop), multiplies
%   each by a sqrt-Hann window and takes the DFT (FFT) of each frame.
%   S is (N/2+1) x nFrames  (only the non-negative frequencies are kept,
%   because the signal is real -> the spectrum is conjugate-symmetric).
x = x(:);
w = sqrt(dsp_hann(N, true));
pad = N;
xp = [zeros(pad,1); x; zeros(pad+N,1)];
nF = floor((length(xp) - N)/hop) + 1;
S = zeros(N/2+1, nF);
for k = 1:nF
    idx = (k-1)*hop + (1:N);
    X = fft(xp(idx) .* w);
    S(:,k) = X(1:N/2+1);
end
info = struct('N', N, 'hop', hop, 'pad', pad, 'len', length(x));
end
