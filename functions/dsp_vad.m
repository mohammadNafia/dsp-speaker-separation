function [segs, info] = dsp_vad(x, fs, opts)
%DSP_VAD  Voice Activity Detection based on short-time energy.
%   1) Cut the signal into 30 ms frames (step 10 ms).
%   2) Energy of each frame in dB.
%   3) Threshold = noise floor + margin  (noise floor = 10th percentile).
%   4) Clean the decision: median smoothing, merge short gaps,
%      drop very short bursts.
%   segs = [startSample endSample] per speech segment.
if nargin < 3, opts = struct(); end
minGap = get_opt(opts, 'minGap', 0.35);   % s, gaps shorter than this are merged
minDur = get_opt(opts, 'minDur', 0.25);   % s, segments shorter than this dropped
marginRatio = get_opt(opts, 'marginRatio', 0.35);

x = x(:);
fl = round(0.030*fs); hop = round(0.010*fs);
nF = max(1, floor((length(x)-fl)/hop) + 1);
E = zeros(nF,1);
for k = 1:nF
    fr = x((k-1)*hop + (1:fl));
    E(k) = 10*log10(mean(fr.^2) + 1e-12);
end
floorE = dsp_percentile(E, 10);
peakE  = dsp_percentile(E, 95);
thr = floorE + max(6, marginRatio*(peakE - floorE));
d = E > thr;
d = medsmooth(d, 5);

% decision per frame -> segments in samples
segs = zeros(0,2);
k = 1;
while k <= nF
    if d(k)
        j = k;
        while j < nF && d(j+1), j = j + 1; end
        segs(end+1,:) = [(k-1)*hop+1, min((j-1)*hop+fl, length(x))]; %#ok<AGROW>
        k = j + 1;
    else
        k = k + 1;
    end
end
% merge close segments
if size(segs,1) > 1
    m = segs(1,:);
    for i = 2:size(segs,1)
        if segs(i,1) - m(end,2) < minGap*fs
            m(end,2) = segs(i,2);
        else
            m(end+1,:) = segs(i,:); %#ok<AGROW>
        end
    end
    segs = m;
end
% remove too-short segments
if ~isempty(segs)
    segs = segs((segs(:,2)-segs(:,1)) >= minDur*fs, :);
end
info = struct('energy_dB', E, 'threshold', thr, 'frameTime', ((0:nF-1)*hop + fl/2)/fs, ...
              'decision', d);
end

function y = medsmooth(d, L)
h = floor(L/2); n = numel(d); y = d;
for i = 1:n
    a = max(1,i-h); b = min(n,i+h);
    y(i) = sum(d(a:b)) > (b-a+1)/2;
end
end
