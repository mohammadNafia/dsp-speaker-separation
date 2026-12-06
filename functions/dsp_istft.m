function x = dsp_istft(S, info)
%DSP_ISTFT  Inverse STFT by weighted overlap-add (inverse of dsp_stft).
N = info.N; hop = info.hop;
w = sqrt(dsp_hann(N, true));
nF = size(S,2);
L = (nF-1)*hop + N;
y = zeros(L,1); wsum = zeros(L,1);
for k = 1:nF
    full = [S(:,k); conj(S(end-1:-1:2,k))];   % rebuild the negative frequencies
    fr = real(ifft(full)) .* w;
    idx = (k-1)*hop + (1:N);
    y(idx) = y(idx) + fr;
    wsum(idx) = wsum(idx) + w.^2;
end
y = y ./ max(wsum, 1e-8);
x = y(info.pad + (1:info.len));
end
