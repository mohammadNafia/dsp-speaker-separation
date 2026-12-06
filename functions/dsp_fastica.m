function [S, W, A] = dsp_fastica(X, nc, maxIter)
%DSP_FASTICA  Independent Component Analysis (FastICA, Hyvarinen 1999).
%   Model: X = A*S   (each microphone hears a different mix of the speakers)
%   Goal:  find W so that S = W*X are as statistically independent
%          (as non-Gaussian) as possible -> each row is one speaker.
%   Steps: centre -> whiten (PCA) -> fixed-point iterations with g = tanh
%          -> symmetric decorrelation of W.
%   X: channels x samples.
if nargin < 2, nc = size(X,1); end
if nargin < 3, maxIter = 300; end
X = X - mean(X, 2);
[E, D] = eig(cov(X'));
[dv, ord] = sort(diag(D), 'descend');
E = E(:, ord(1:nc)); dv = dv(1:nc);
V = diag(1 ./ sqrt(dv)) * E';          % whitening matrix
Z = V * X;
T = size(Z, 2);
W = orth_sym(randn(nc));
for it = 1:maxIter
    Wold = W;
    Y = W * Z;
    G = tanh(Y);
    Gp = 1 - G.^2;
    W = (G * Z') / T - diag(mean(Gp, 2)) * W;
    W = orth_sym(W);
    if max(abs(abs(diag(W * Wold')) - 1)) < 1e-6, break; end
end
S = W * Z;
W = W * V;
A = pinv(W);
end

function W = orth_sym(W)
[E, D] = eig(W * W');
W = E * diag(1 ./ sqrt(diag(D))) * E' * W;
end
