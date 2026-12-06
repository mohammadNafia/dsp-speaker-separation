function h = dsp_fir(type, fc, fs, order)
%DSP_FIR  Linear-phase FIR filter by the windowed-sinc method.
%   h = dsp_fir('low',  fc,       fs, order)   low-pass, cutoff fc (Hz)
%   h = dsp_fir('high', fc,       fs, order)   high-pass
%   h = dsp_fir('band', [f1 f2],  fs, order)   band-pass
%   order must be even -> filter length order+1 (symmetric = linear phase)
%
%   Ideal low-pass impulse response:  h[n] = 2*fc/fs * sinc(2*fc/fs * n)
%   It is infinite, so we truncate it and multiply by a Hamming window.
if mod(order,2) == 1, order = order + 1; end
n = (-order/2 : order/2)';
w = dsp_hamming(order+1);
lp = @(f) (2*f/fs) * local_sinc(2*f/fs*n);
switch lower(type)
    case 'low'
        h = lp(fc) .* w;
    case 'high'
        d = double(n == 0);                 % delta = all-pass
        h = (d - lp(fc)) .* w;
    case 'band'
        h = (lp(fc(2)) - lp(fc(1))) .* w;   % LP(f2) - LP(f1)
    otherwise
        error('dsp_fir: unknown type %s', type);
end
end

function y = local_sinc(x)
y = ones(size(x));
k = x ~= 0;
y(k) = sin(pi*x(k)) ./ (pi*x(k));
end
