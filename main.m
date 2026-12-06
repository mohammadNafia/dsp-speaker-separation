%% =======================================================================
%  Speaker Separation & Noise Removal  -  DSP project (MATLAB)
%  Al-Nahrain University - AI & Robotics Engineering - Digital Signal Processing
%
%  Run this file (F5). It asks a few questions in the Command Window:
%    Mode 1 : people speak one at a time, ONE microphone
%    Mode 2 : people speak at the same time, THREE microphones (ICA)
%  Source  : demo (synthetic voices, no mic needed) / microphone / audio files
%
%  No toolbox is required: FIR filters, STFT, spectrogram, pitch, MFCC,
%  VAD, cross-correlation and FastICA are all written from scratch in
%  the "functions" folder.
%  =======================================================================
clc; close all;
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'functions'));

fprintf('=====================================================\n');
fprintf('  SPEAKER SEPARATION & NOISE REMOVAL  (DSP / MATLAB)\n');
fprintf('=====================================================\n\n');
fprintf('Choose the situation:\n');
fprintf('  1) Turn-taking   - one person speaks at a time (1 microphone)\n');
fprintf('  2) Overlapping   - people speak together (3 microphones + ICA)\n');
mode = ask('Mode', 1);

fprintf('\nAudio source:\n');
fprintf('  1) Demo   - synthetic voices (works without a microphone)\n');
if mode == 1
    fprintf('  2) Record - use the laptop microphone now\n');
end
fprintf('  3) Files  - load recordings from disk\n');
src = ask('Source', 1);
sources = {'demo', 'record', 'files'};
if mode == 2 && src == 2, src = 3; end

cfg = struct();
cfg.fs        = 16000;          % sampling rate (Hz): voice < 4 kHz -> Nyquist OK
cfg.source    = sources{src};
cfg.seed      = 1;
cfg.chunkSec  = 1.0;            % speaker decision every 1 s of speech
cfg.mergeGap  = 1.0;            % same speaker within 1 s = same turn
cfg.syncSec   = 3;              % seconds used to find the clap (mode 2)
cfg.skipSec   = 0.6;            % cut the clap before ICA (mode 2)
cfg.outDir    = fullfile(here, 'results');
cfg.save      = true;
cfg.plot      = true;
cfg.verbose   = true;

if mode == 1
    cfg.nSpeakers = ask('Number of speakers (1-4)', 3);
    cfg.nSpeakers = min(max(round(cfg.nSpeakers), 1), 4);
    if cfg.nSpeakers == 1
        fprintf('  1 speaker: the system only cleans and analyses the voice (no separation).\n');
    end
end
fprintf('\nExtra noise to ADD (to test the system). Type Inf for no extra noise.\n');
cfg.snr = ask('SNR in dB', 10);
nt = ask('Noise type: 1) white  2) mixed (white + 50 Hz hum + rumble)', 2);
if nt == 1, cfg.noiseType = 'white'; else, cfg.noiseType = 'mixed'; end

cfg.transcribe = 'none'; cfg.lang = 'ar';
if ~strcmp(cfg.source, 'demo')
    fprintf('\nSpeech to text:\n  1) none\n  2) MATLAB speech2text (English, Audio Toolbox)\n  3) Whisper via Python (Arabic/English, offline)\n');
    tr = ask('Choice', 1);
    opts = {'none', 'matlab', 'whisper'}; cfg.transcribe = opts{min(max(tr,1),3)};
    if strcmp(cfg.transcribe, 'whisper'), cfg.lang = ask('Language code (ar / en)', 'ar', true); end
    if strcmp(cfg.transcribe, 'matlab'), cfg.lang = 'en'; end
end
if strcmp(cfg.source, 'record')
    cfg.enrollSec = ask('Enrollment length per person (s)', 8);
    cfg.convSec   = ask('Conversation length (s)', 30);
else
    cfg.enrollSec = 8; cfg.convSec = 30;
end
if mode == 2
    cfg.useEnroll = false;
    if strcmp(cfg.source, 'files')
        e = ask('Do you also have one solo recording per person to name them? 1) yes 0) no', 0);
        cfg.useEnroll = e == 1;
        if cfg.useEnroll
            r = ask('Record the solo samples now (1) or load files (0)?', 0);
            if r == 1, cfg.source = 'record'; end
        end
    end
end

if mode == 1
    R = run_mode1(cfg);
else
    R = run_mode2(cfg);
end
fprintf('\nDone. Variable R in the workspace holds every intermediate result.\n');
fprintf('WAV files (before / after / removed noise / each person) are in the results folder.\n');
if ask('Open the listening menu now? 1) yes 0) no', 1) == 1
    listen_menu(R);
end
fprintf('To listen again later:  run listen_results.m\n');
