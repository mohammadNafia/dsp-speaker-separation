function report_mode2(R)
%REPORT_MODE2  Print the results of mode 2.
if ~R.cfg.verbose, return; end
M = R.metrics;
fprintf('\n----------------------- RESULTS -----------------------\n');
fprintf('Mixing matrix estimated by ICA (A = inv(W)), columns = persons:\n');
disp(round(R.A(:, :) * 100)/100);
for s = 1:3
    fprintf('Person %d : pitch %6.1f Hz', s, R.f0(s));
    if isfield(M, 'snrICA')
        fprintf(' | SNR best mic %6.2f dB -> after ICA %6.2f dB -> after denoise %6.2f dB', ...
            M.snrBestMic(s), M.snrICA(s), M.snrFinal(s));
    end
    fprintf('\n');
    if ~isempty(R.texts{s}), fprintf('   text: %s\n', R.texts{s}); end
end
if isfield(M, 'lagError_ms')
    fprintf('Alignment error (ms): %s\n', sprintf('%.2f ', M.lagError_ms));
    fprintf('Persons named correctly: %d\n', M.correctNames);
end
fprintf('-------------------------------------------------------\n');
end
