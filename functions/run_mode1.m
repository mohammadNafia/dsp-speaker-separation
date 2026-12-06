function R = run_mode1(cfg)
%RUN_MODE1  Mode 1 - people speak ONE AT A TIME, recorded with ONE microphone.
%   Pipeline:
%     enrollment samples + conversation
%       -> (optional) add noise at a chosen SNR
%       -> noise reduction (band-pass FIR + spectral subtraction)
%       -> voice fingerprint (pitch + MFCC) of every person from enrollment
%       -> VAD: find where speech is
%       -> identify who is speaking in every 1-second chunk
%       -> merge chunks into speaker turns, build one track per person
%       -> (optional) speech-to-text per turn
%       -> metrics + figures + saved WAV/TXT files
fs = cfg.fs; nS = cfg.nSpeakers;
say(cfg, '\n=== MODE 1: turn-taking, single microphone (%d speakers) ===\n', nS);

%% 1) Get the audio
truth = [];
if strcmp(cfg.source, 'demo')
    [enroll, clean, truth] = make_demo_conversation(fs, nS, cfg.seed);
    say(cfg, 'Demo data: synthetic voices, %.1f s conversation.\n', numel(clean)/fs);
else
    enroll = cell(1, nS);
    if nS > 1
        for s = 1:nS
            enroll{s} = acquire_audio(cfg, sprintf('Person %d - enrollment sample (talk normally)', s), cfg.enrollSec);
        end
        clean = acquire_audio(cfg, 'Conversation - speak ONE AT A TIME with short pauses', cfg.convSec);
    else
        clean = acquire_audio(cfg, 'Recording - start with 1 second of silence, then talk', cfg.convSec);
    end
end

%% 2) Add noise (controlled experiment)
set_seed(cfg.seed + 7);
noisy = dsp_add_noise(clean, cfg.snr, cfg.noiseType, fs);
if nS > 1
    enrollNoisy = cellfun(@(e) dsp_add_noise(e, cfg.snr, cfg.noiseType, fs), enroll, 'UniformOutput', false);
end

%% 3) Noise reduction
[den, dinfo] = dsp_denoise(noisy, fs);

%% 4) Voice fingerprints (only needed when there is more than one person)
warnings = {};
if nS > 1
    enrollDen = cellfun(@(e) dsp_denoise(e, fs), enrollNoisy, 'UniformOutput', false);
    model = dsp_enroll(enrollDen, fs);
    say(cfg, 'Enrollment pitch (Hz): %s\n', sprintf('%6.1f ', model.f0));
    % Similar voices warning: pitch difference in semitones = 12*log2(f1/f2)
    for a = 1:nS-1
        for b = a+1:nS
            st = abs(12*log2(model.f0(a)/model.f0(b)));
            if isnan(st)
                w = sprintf('Person %d or %d: no clear pitch in the enrollment sample - record it again.', a, b);
            elseif st < 2
                w = sprintf(['Persons %d and %d have very similar voices (%.0f Hz vs %.0f Hz, %.1f semitones apart). ' ...
                    'Separation may be wrong. Are they really two different people?'], a, b, model.f0(a), model.f0(b), st);
            else
                continue;
            end
            warnings{end+1} = w; %#ok<AGROW>
            if cfg.verbose, fprintf(2, '\n  WARNING: %s\n', w); end
        end
    end
else
    model = struct('f0', NaN, 'n', 1);
end

%% 5) Voice activity detection
[segs, vinfo] = dsp_vad(den, fs);
say(cfg, 'Speech segments found: %d\n', size(segs,1));

%% 6) Identify the speaker of every 1-second chunk
chunkLen = round(cfg.chunkSec * fs);
chunks = zeros(0, 4);   % [start end id conf]
for i = 1:size(segs,1)
    a = segs(i,1); b = segs(i,2);
    nC = max(1, round((b - a + 1)/chunkLen));
    edges = round(linspace(a, b+1, nC+1));
    for c = 1:nC
        idx = edges(c):edges(c+1)-1;
        if nS > 1
            [id, conf] = dsp_identify(dsp_features(den(idx), fs), model);
        else
            id = 1; conf = 1;
        end
        chunks(end+1,:) = [idx(1) idx(end) id conf]; %#ok<AGROW>
    end
end
% smoothing: a single chunk between two chunks of the same person
% (inside one segment) is most likely a mistake
for k = 2:size(chunks,1)-1
    if chunks(k-1,3) == chunks(k+1,3) && chunks(k,3) ~= chunks(k-1,3) ...
            && chunks(k,1) == chunks(k-1,2)+1 && chunks(k+1,1) == chunks(k,2)+1 ...
            && chunks(k,4) < 0.8
        chunks(k,3) = chunks(k-1,3);
    end
end

%% 7) Merge into turns
turns = zeros(0, 3);    % [start end id]
for k = 1:size(chunks,1)
    if ~isempty(turns) && turns(end,3) == chunks(k,3) && chunks(k,1) - turns(end,2) < cfg.mergeGap*fs
        turns(end,2) = chunks(k,2);
    else
        turns(end+1,:) = chunks(k,1:3); %#ok<AGROW>
    end
end

%% 8) One clean track per person + pitch per person
tracks = zeros(numel(den), nS);
for k = 1:size(turns,1)
    idx = turns(k,1):turns(k,2);
    tracks(idx, turns(k,3)) = den(idx);
end
f0person = nan(1, nS);
for s = 1:nS
    if any(tracks(:,s)), f0person(s) = dsp_pitch(tracks(:,s), fs); end
end

%% 9) Speech to text per turn
texts = cell(size(turns,1), 1);
for k = 1:size(turns,1)
    texts{k} = dsp_transcribe(den(turns(k,1):turns(k,2)), fs, cfg.transcribe, cfg.lang);
end

%% 10) Metrics
M = struct();
M.snrIn  = dsp_snr(clean, noisy);
M.snrOut = dsp_snr(clean, den);
M.snrGain = M.snrOut - M.snrIn;
if ~isempty(truth) && nS > 1
    pred = zeros(numel(den),1);
    for k = 1:size(turns,1), pred(turns(k,1):turns(k,2)) = turns(k,3); end
    sp = truth.labels > 0;
    M.speakerAccuracy = 100 * mean(pred(sp & pred > 0) == truth.labels(sp & pred > 0));
    M.missedSpeech    = 100 * mean(pred(sp) == 0);
    M.falseAlarm      = 100 * mean(pred(~sp) > 0);
    M.diarizationAcc  = 100 * mean(pred(sp) == truth.labels(sp));
end

R = struct('cfg', cfg, 'fs', fs, 'clean', clean, 'noisy', noisy, 'den', den, ...
    'dinfo', dinfo, 'segs', segs, 'vinfo', vinfo, 'chunks', chunks, 'turns', turns, ...
    'tracks', tracks, 'f0person', f0person, 'model', model, 'texts', {texts}, ...
    'metrics', M, 'truth', truth, 'warnings', {warnings}, 'removed', noisy - den);
if nS == 1, R.model.f0 = R.f0person; end

%% 11) Report, save, plot
report_mode1(R);
if cfg.save, save_mode1(R); end
if cfg.plot, plot_mode1(R); end
end

% ------------------------------------------------------------------------
function [enroll, clean, truth] = make_demo_conversation(fs, nS, seed)
f0s    = [115 215 150 185];
scales = [1.00 1.17 1.05 1.12];
enroll = cell(1, nS);
for s = 1:nS
    enroll{s} = demo_voice(fs, 5, f0s(s), scales(s), seed*100 + s);
end
order = [1 2 3 1 3 2 1 2 3 4 1 4];
order = order(order <= nS);
order = order(1:min(numel(order), 3*nS));
set_seed(seed);
clean = zeros(round(0.8*fs), 1); labels = zeros(size(clean));
for k = 1:numel(order)
    s = order(k);
    v = demo_voice(fs, 2 + 1.5*rand, f0s(s), scales(s), seed*1000 + k);
    gap = zeros(round((0.6 + 0.4*rand)*fs), 1);
    clean  = [clean; v; gap];                                %#ok<AGROW>
    labels = [labels; s*ones(size(v)); zeros(size(gap))];          %#ok<AGROW>
end
% label only where the synthetic voice is actually active (envelope)
env = abs(clean) > 1e-3;
env = conv(double(env), ones(round(0.05*fs),1), 'same') > 0;
labels(~env) = 0;
truth = struct('labels', labels, 'order', order, 'f0', f0s(1:nS));
end
