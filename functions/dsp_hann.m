function w = dsp_hann(N, periodic)
%DSP_HANN  Hann window (written from scratch, no toolbox needed).
%   w = dsp_hann(N)            symmetric window (for filter design / analysis)
%   w = dsp_hann(N, true)      periodic window (for STFT with perfect reconstruction)
if nargin < 2, periodic = false; end
n = (0:N-1)';
if periodic
    w = 0.5 - 0.5*cos(2*pi*n/N);
else
    w = 0.5 - 0.5*cos(2*pi*n/(N-1));
end
end
