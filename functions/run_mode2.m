function R = run_mode2(cfg)
%RUN_MODE2  Mode 2 - people speak AT THE SAME TIME, recorded with 3 microphones
%   (e.g. 3 phones placed at different spots in the room).
%   Pipeline:
%     3 recordings
%       -> band-pass filter (same linear filter on all mics)
%       -> time alignment by cross-correlation (phones never start together;
%          a hand clap at the start gives a sharp common event)
%       -> ICA (FastICA): un-mix  X = A*S  into independent sources S
%       -> spectral subtraction on every separated source
%       -> name each source (voice fingerprints if enrollment exists,
%          otherwise ordered by pitch)
%       -> (optional) speech-to-text per person
fs = cfg.fs; nS = 3;
say(cfg, '\n=== MODE 2: overlapping speech, 3 microphones + ICA ===\n');

%% 1) Get the audio
truth = [];
if strcmp(cfg.source, 'demo')
    [mics, enroll, truth] = make_demo_mixture(fs, cfg);
    say(cfg, 'Demo data: 3 synthetic voices talking at the same time, 3 virtual mics.\n');
else
    c2 = cfg; c2.source = 'files';
    mics = cell(1, 3);
    for m = 1:3
        mics{m} = acquire_audio(c2, sprintf('Microphone %d recording', m), 0);
    end
    enroll = {};
    if cfg.useEnroll
        for s = 1:nS
            enroll{s} = acquire_audio(cfg, sprintf('Person %d - enrollment sample (alone)', s), cfg.enrollSec); %#ok<AGROW>
        end
    end
end
for m = 1:3, mics{m} = dsp_add_noise(mics{m}, cfg.snr, cfg.noiseType, fs); end

%% 2) Band-pass every microphone (linear -> keeps the mixing model valid)
h = dsp_fir('band', [80 4000], fs, 512);
for m = 1:3, mics{m} = dsp_filter(h, mics{m}); end

%% 3) Align the recordings with cross-correlation
win = min(cellfun(@numel, mics));
win = min(win, round(cfg.syncSec*fs));      % use the first seconds (clap)
lags = zeros(1,3);
for m = 2:3
    lags(m) = dsp_align(mics{1}(1:win), mics{m}(1:win));
end
say(cfg, 'Estimated offsets (ms): mic2 = %.1f, mic3 = %.1f\n', 1000*lags(2)/fs, 1000*lags(3)/fs);
aligned = cell(1,3);
for m = 1:3
    if lags(m) >= 0
        aligned{m} = [zeros(lags(m),1); mics{m}];
    else
        aligned{m} = mics{m}(1-lags(m):end);
    end
end
L = min(cellfun(@numel, aligned));
st = 1 + round(cfg.skipSec*fs);              % drop the clap itself
X = zeros(3, L-st+1);
for m = 1:3, X(m,:) = aligned{m}(st:L)'; end

%% 4) ICA
set_seed(cfg.seed);
[S, W, A] = dsp_fastica(X, nS);
for k = 1:nS, S(k,:) = S(k,:) / max(abs(S(k,:))); end

%% 5) Clean every separated source
Sd = zeros(size(S));
for k = 1:nS, Sd(k,:) = dsp_denoise(S(k,:)', fs)'; end

%% 6) Name the sources
f0src = zeros(1, nS);
for k = 1:nS, f0src(k) = dsp_pitch(Sd(k,:)', fs); end
if ~isempty(enroll)
    model = dsp_enroll(cellfun(@(e) dsp_denoise(dsp_add_noise(e, cfg.snr, cfg.noiseType, fs), fs), enroll, 'UniformOutput', false), fs);
    D = zeros(nS);
    for k = 1:nS
        [~, ~, D(k,:)] = dsp_identify(dsp_features(Sd(k,:)', fs), model);
    end
    P = perms(1:nS); best = inf;
    for p = 1:size(P,1)
        c = sum(D(sub2ind([nS nS], 1:nS, P(p,:))));
        if c < best, best = c; person = P(p,:); end
    end
else
    model = [];
    [~, ord] = sort(f0src); person(ord) = 1:nS;
end
[~, inv] = sort(person);                     % row index for person 1..3
S = S(inv,:); Sd = Sd(inv,:); f0src = f0src(inv); A = A(:, inv); W = W(inv, :);

%% 7) Speech to text
texts = cell(1, nS);
for s = 1:nS, texts{s} = dsp_transcribe(Sd(s,:)', fs, cfg.transcribe, cfg.lang); end

%% 8) Metrics (only possible when the true sources are known = demo)
M = struct('lags', lags);
if ~isempty(truth)
    Ttrue = truth.sources(:, st:st+size(X,2)-1);
    for s = 1:nS
        M.snrBestMic(s) = max(arrayfun(@(m) dsp_snr(Ttrue(s,:), X(m,:)), 1:3));
        M.snrICA(s)     = dsp_snr(Ttrue(s,:), S(s,:));
        M.snrFinal(s)   = dsp_snr(Ttrue(s,:), Sd(s,:));
    end
    M.lagError_ms = 1000*(lags - truth.lags)/fs;
    M.correctNames = all(abs(f0src - truth.f0) < 25);
end

R = struct('cfg', cfg, 'fs', fs, 'mics', {mics}, 'X', X, 'S', S, 'Sd', Sd, 'W', W, 'A', A, ...
    'lags', lags, 'f0', f0src, 'texts', {texts}, 'metrics', M, 'truth', truth, 'start', st);

report_mode2(R);
if cfg.save, save_mode2(R); end
if cfg.plot, plot_mode2(R); end
end

% ------------------------------------------------------------------------
function [mics, enroll, truth] = make_demo_mixture(fs, cfg)
f0s = [115 215 150]; scales = [1.00 1.17 1.05];
dur = 7; lead = round(0.8*fs);
src = zeros(3, lead + round(dur*fs));
enroll = cell(1,3);
for s = 1:3
    v = demo_voice(fs, dur, f0s(s), scales(s), cfg.seed*500 + s, true);
    src(s, lead+1:lead+numel(v)) = v';
    enroll{s} = demo_voice(fs, 5, f0s(s), scales(s), cfg.seed*100 + s);
end
% mixing: each mic is closer to one person
A = [1.0 0.6 0.4; 0.5 1.0 0.6; 0.4 0.5 1.0];
mix = A * src;
% a hand clap at 0.3 s heard by all microphones
set_seed(cfg.seed + 3);
clapIdx = round(0.3*fs) + (0:round(0.01*fs));
clap = randn(1, numel(clapIdx)) .* exp(-(0:numel(clapIdx)-1)/(0.002*fs));
mix(:, clapIdx) = mix(:, clapIdx) + 2*[1;1;1]*clap;
% every phone started recording at a different moment
startDelay = round([0 0.23 0.41]*fs);
mics = cell(1,3);
for m = 1:3, mics{m} = mix(m, startDelay(m)+1:end)'; end
% mic m must be delayed by startDelay(m) samples to line up with mic 1
truth = struct('sources', src, 'A', A, 'lags', startDelay, 'f0', f0s);
end
