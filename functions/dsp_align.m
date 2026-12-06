function lag = dsp_align(ref, x)
%DSP_ALIGN  Time offset between two recordings by cross-correlation.
%   r[k] = sum ref[n] * x[n-k], computed via FFT:  IFFT( FFT(ref) .* conj(FFT(x)) ).
%   The lag of the maximum tells how many samples x must be delayed to line
%   up with ref (negative = x must be advanced).
ref = ref(:); x = x(:);
n = 2^nextpow2(length(ref) + length(x));
r = real(ifft(fft(ref, n) .* conj(fft(x, n))));
[~, i] = max(abs(r));
lag = i - 1;
if lag > n/2, lag = lag - n; end
end
