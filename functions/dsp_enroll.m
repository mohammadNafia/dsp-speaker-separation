function model = dsp_enroll(clips, fs)
%DSP_ENROLL  Build a voice model for each person from a short sample.
%   Each clip (already denoised) -> keep speech parts (VAD) -> cut into
%   1-second chunks -> fingerprint of each chunk. The model stores, per
%   person, the mean fingerprint and its median pitch, plus a pooled
%   standard deviation used to normalise distances.
nS = numel(clips);
model.mu = []; model.f0 = zeros(1,nS); allF = []; who = [];
for s = 1:nS
    x = clips{s}(:);
    segs = dsp_vad(x, fs);
    sp = [];
    for i = 1:size(segs,1), sp = [sp; x(segs(i,1):segs(i,2))]; end %#ok<AGROW>
    if numel(sp) < fs, sp = x; end
    L = fs; nC = max(1, floor(numel(sp)/L));
    F = zeros(nC, 13);
    for c = 1:nC
        F(c,:) = dsp_features(sp((c-1)*L + (1:min(L,numel(sp)))), fs);
    end
    F = fillnan(F);
    model.mu(s,:) = mean(F, 1);
    model.f0(s) = dsp_pitch(sp, fs);
    allF = [allF; F - mean(F,1)]; %#ok<AGROW>
    who = [who; s*ones(nC,1)]; %#ok<AGROW>
end
sd = std(allF, 0, 1);
sd(sd < 1e-3) = 1;
sd(1) = max(sd(1), 0.75);     % pitch spread at least 0.75 semitone
model.sd = sd;
model.w = [3, ones(1,12)/2];  % pitch counts more than each MFCC
model.n = nS;
end

function F = fillnan(F)
for j = 1:size(F,2)
    c = F(:,j); m = mean(c(~isnan(c)));
    if isnan(m), m = 0; end
    c(isnan(c)) = m; F(:,j) = c;
end
end
