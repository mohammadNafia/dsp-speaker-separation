function [y, noise] = dsp_add_noise(x, snr_dB, type, fs)
%DSP_ADD_NOISE  Add noise to reach an exact SNR (in dB).
%   SNR = 10*log10(Psignal / Pnoise)  ->  Pnoise = Psignal / 10^(SNR/10)
%   type: 'white'  - white Gaussian noise (flat spectrum)
%         'mixed'  - white noise + 50 Hz mains/generator hum and harmonics
%                    + low-frequency rumble (more realistic for a room)
x = x(:);
if isinf(snr_dB), y = x; noise = zeros(size(x)); return; end
if nargin < 3, type = 'white'; end
if nargin < 4, fs = 16000; end
n = length(x);
switch lower(type)
    case 'white'
        noise = randn(n,1);
    case 'mixed'
        t = (0:n-1)'/fs;
        hum = 0;
        for k = 1:5
            hum = hum + (1/k)*sin(2*pi*50*k*t + 2*pi*rand);
        end
        rumble = dsp_filter(dsp_fir('low', 150, fs, 256), randn(n,1));
        w = randn(n,1);
        noise = w/std(w) + 0.8*hum/std(hum) + 0.6*rumble/std(rumble);
    otherwise
        error('dsp_add_noise: unknown type %s', type);
end
Ps = mean(x.^2);
Pn = Ps / 10^(snr_dB/10);
noise = noise * sqrt(Pn / mean(noise.^2));
y = x + noise;
end
