function w = dsp_hamming(N)
%DSP_HAMMING  Hamming window (from scratch).
n = (0:N-1)';
w = 0.54 - 0.46*cos(2*pi*n/(N-1));
end
