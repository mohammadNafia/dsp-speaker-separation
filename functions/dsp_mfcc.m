function [C, frameE] = dsp_mfcc(x, fs, nCoef)
%DSP_MFCC  Mel-Frequency Cepstral Coefficients (from scratch).
%   Describes the SHAPE of the spectrum (vocal-tract / timbre of a person):
%   frame -> Hamming window -> |FFT|^2 -> Mel filter bank (20 triangular
%   filters spaced like the human ear) -> log -> DCT -> first nCoef values.
if nargin < 3, nCoef = 13; end
x = x(:);
fl = round(0.025*fs); hop = round(0.010*fs); nfft = 512;
nF = max(0, floor((length(x)-fl)/hop) + 1);
nMel = 20; fLo = 80; fHi = min(4000, fs/2);
mel  = @(f) 2595*log10(1 + f/700);
imel = @(m) 700*(10.^(m/2595) - 1);
edges = imel(linspace(mel(fLo), mel(fHi), nMel+2));
bins = floor(edges/fs*nfft) + 1;
H = zeros(nMel, nfft/2+1);
for m = 1:nMel
    for b = bins(m):bins(m+1)
        H(m,b) = (b - bins(m)) / max(bins(m+1)-bins(m),1);
    end
    for b = bins(m+1):bins(m+2)
        H(m,b) = (bins(m+2) - b) / max(bins(m+2)-bins(m+1),1);
    end
end
% DCT-II matrix
[kk, nn] = meshgrid(0:nMel-1, 0:nCoef-1);
D = cos(pi*nn.*(2*kk+1)/(2*nMel));
w = dsp_hamming(fl);
C = zeros(nF, nCoef); frameE = zeros(nF,1);
for k = 1:nF
    fr = x((k-1)*hop + (1:fl));
    frameE(k) = mean(fr.^2);
    X = abs(fft(fr.*w, nfft)).^2;
    melE = H * X(1:nfft/2+1);
    C(k,:) = (D * log(melE + 1e-10))';
end
end
