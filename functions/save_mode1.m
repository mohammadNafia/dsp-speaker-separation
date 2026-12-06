function save_mode1(R)
%SAVE_MODE1  Save every result as a WAV file you can open in any player:
%   mode1_0_original_recording.wav  recording without the added test noise
%   mode1_1_BEFORE_noisy.wav        input of the system
%   mode1_2_AFTER_cleaned.wav       output after band-pass + spectral subtraction
%   mode1_3_removed_noise.wav       only the noise that was removed (before - after)
%   mode1_person_k.wav              each person alone (cleaned)
%   mode1_transcript.txt            who spoke when (+ text if enabled)
%   last_run.mat                    everything, for listen_results.m
d = R.cfg.outDir; fs = R.fs;
if ~exist(d, 'dir'), mkdir(d); end
% one common scale for before / after / removed, so their loudness can be compared
g = 0.9 / max([abs(R.noisy(:)); abs(R.den(:)); eps]);
if ~isinf(R.cfg.snr)
    audiowrite(fullfile(d, 'mode1_0_original_recording.wav'), clip(g*R.clean), fs);
end
audiowrite(fullfile(d, 'mode1_1_BEFORE_noisy.wav'),   clip(g*R.noisy),   fs);
audiowrite(fullfile(d, 'mode1_2_AFTER_cleaned.wav'),  clip(g*R.den),     fs);
audiowrite(fullfile(d, 'mode1_3_removed_noise.wav'),  clip(g*R.removed), fs);
for s = 1:size(R.tracks,2)
    x = R.tracks(:,s);
    audiowrite(fullfile(d, sprintf('mode1_person_%d.wav', s)), 0.9*x/max(abs(x)+eps), fs);
end
fid = fopen(fullfile(d, 'mode1_transcript.txt'), 'w', 'n', 'UTF-8');
for k = 1:numel(R.warnings), fprintf(fid, 'WARNING: %s\n', R.warnings{k}); end
for k = 1:size(R.turns,1)
    t = R.texts{k}; if isempty(t), t = '(speech)'; end
    fprintf(fid, '[%6.2f s - %6.2f s] Person %d: %s\n', R.turns(k,1)/fs, R.turns(k,2)/fs, R.turns(k,3), t);
end
fclose(fid);
save(fullfile(d, 'last_run.mat'), 'R');
fprintf('Files saved in: %s\n', d);
end

function y = clip(x)
y = max(min(x, 0.999), -0.999);
end
