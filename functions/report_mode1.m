function report_mode1(R)
%REPORT_MODE1  Print the results of mode 1 in the Command Window.
if ~R.cfg.verbose, return; end
fs = R.fs; M = R.metrics;
fprintf('\n----------------------- RESULTS -----------------------\n');
fprintf('Input SNR            : %6.2f dB\n', M.snrIn);
fprintf('Output SNR (cleaned) : %6.2f dB   (gain %+.2f dB)\n', M.snrOut, M.snrGain);
if isfield(M, 'speakerAccuracy')
    fprintf('Speaker ID accuracy  : %6.1f %%  (on detected speech)\n', M.speakerAccuracy);
    fprintf('Overall diarization  : %6.1f %%  (missed %.1f %%, false alarm %.1f %%)\n', ...
        M.diarizationAcc, M.missedSpeech, M.falseAlarm);
end
for k = 1:numel(R.warnings), fprintf('WARNING: %s\n', R.warnings{k}); end
fprintf('\nPitch of each person (Hz):\n');
for s = 1:numel(R.f0person)
    fprintf('  Person %d : enrollment %6.1f | in conversation %6.1f\n', s, R.model.f0(s), R.f0person(s));
end
fprintf('\nTranscript:\n');
for k = 1:size(R.turns,1)
    t = R.texts{k}; if isempty(t), t = '(speech)'; end
    fprintf('  [%s - %s] Person %d: %s\n', mmss(R.turns(k,1)/fs), mmss(R.turns(k,2)/fs), R.turns(k,3), t);
end
fprintf('-------------------------------------------------------\n');
end

function s = mmss(t)
s = sprintf('%02d:%04.1f', floor(t/60), mod(t,60));
end
