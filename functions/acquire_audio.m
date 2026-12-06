function x = acquire_audio(cfg, prompt, seconds)
%ACQUIRE_AUDIO  Get one mono recording at cfg.fs, either from the
%   microphone (cfg.source = 'record') or from a file (cfg.source = 'files').
switch cfg.source
    case 'record'
        fprintf('\n>> %s\n   Press ENTER and speak for %g seconds...', prompt, seconds);
        input('', 's');
        rec = audiorecorder(cfg.fs, 16, 1);
        recordblocking(rec, seconds);
        x = getaudiodata(rec);
        fprintf('   recorded.\n');
    case 'files'
        fprintf('\n>> %s : choose an audio file\n', prompt);
        [f, p] = uigetfile({'*.wav;*.mp3;*.m4a;*.ogg;*.flac', 'Audio files'}, prompt);
        if isequal(f, 0), error('No file selected.'); end
        [x, fsIn] = audioread(fullfile(p, f));
        x = mean(x, 2);
        x = dsp_resample(x, fsIn, cfg.fs);
        fprintf('   loaded %s (%.1f s)\n', f, numel(x)/cfg.fs);
    otherwise
        error('acquire_audio: unknown source');
end
x = x(:) - mean(x);
end
