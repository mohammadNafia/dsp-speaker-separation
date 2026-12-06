function save_mode2(R)
%SAVE_MODE2  Save microphones, separated voices, removed noise and text.
d = R.cfg.outDir; fs = R.fs;
if ~exist(d, 'dir'), mkdir(d); end
nrm = @(x) 0.9 * x / max(abs(x(:)) + eps);
for m = 1:3
    audiowrite(fullfile(d, sprintf('mode2_BEFORE_mic_%d.wav', m)), nrm(R.X(m,:)'), fs);
end
for s = 1:3
    audiowrite(fullfile(d, sprintf('mode2_AFTER_person_%d.wav', s)), nrm(R.Sd(s,:)'), fs);
    audiowrite(fullfile(d, sprintf('mode2_removed_noise_person_%d.wav', s)), ...
        max(min(0.9*(R.S(s,:) - R.Sd(s,:))'/max(abs(R.S(s,:))+eps), 0.999), -0.999), fs);
end
fid = fopen(fullfile(d, 'mode2_transcript.txt'), 'w', 'n', 'UTF-8');
for s = 1:3
    t = R.texts{s}; if isempty(t), t = '(speech)'; end
    fprintf(fid, 'Person %d (pitch %.0f Hz): %s\n', s, R.f0(s), t);
end
fclose(fid);
save(fullfile(d, 'last_run.mat'), 'R');
fprintf('Files saved in: %s\n', d);
end
