%% =======================================================================
%  THE SCIENTIFIC EXPERIMENT:  "How does noise level affect the system?"
%  Repeats mode 1 and mode 2 on the demo voices for several SNR values,
%  then plots:  output SNR vs input SNR,  speaker accuracy vs input SNR.
%  Results are saved in results/experiment_snr.csv and a figure.
%  =======================================================================
clc; close all;
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'functions'));
outDir = fullfile(here, 'results'); if ~exist(outDir, 'dir'), mkdir(outDir); end

snrList = [30 20 15 10 5 0 -5];
base = struct('fs', 16000, 'source', 'demo', 'noiseType', 'mixed', 'seed', 1, ...
    'chunkSec', 1, 'mergeGap', 1, 'transcribe', 'none', 'lang', 'ar', 'outDir', outDir, ...
    'save', false, 'plot', false, 'verbose', false, 'enrollSec', 8, 'convSec', 30, ...
    'syncSec', 3, 'skipSec', 0.6, 'useEnroll', true, 'nSpeakers', 3);

n = numel(snrList);
m1in = zeros(1,n); m1out = m1in; m1acc = m1in; m1dia = m1in;
m2mic = m1in; m2ica = m1in; m2fin = m1in;
for i = 1:n
    c = base; c.snr = snrList(i);
    fprintf('SNR = %3d dB ...', snrList(i));
    R1 = run_mode1(c);
    m1in(i) = R1.metrics.snrIn; m1out(i) = R1.metrics.snrOut;
    m1acc(i) = R1.metrics.speakerAccuracy; m1dia(i) = R1.metrics.diarizationAcc;
    c.noiseType = 'white';
    R2 = run_mode2(c);
    m2mic(i) = mean(R2.metrics.snrBestMic); m2ica(i) = mean(R2.metrics.snrICA); m2fin(i) = mean(R2.metrics.snrFinal);
    fprintf(' mode1: %5.1f -> %5.1f dB, ID %5.1f %% | mode2: %5.1f -> %5.1f dB\n', ...
        m1in(i), m1out(i), m1acc(i), m2mic(i), m2fin(i));
end

T = [snrList' m1in' m1out' (m1out-m1in)' m1acc' m1dia' m2mic' m2ica' m2fin'];
fid = fopen(fullfile(outDir, 'experiment_snr.csv'), 'w');
fprintf(fid, 'target_SNR_dB,mode1_SNR_in,mode1_SNR_out,mode1_gain,mode1_speaker_acc,mode1_diarization_acc,mode2_SNR_best_mic,mode2_SNR_after_ICA,mode2_SNR_final\n');
fprintf(fid, '%g,%.2f,%.2f,%.2f,%.1f,%.1f,%.2f,%.2f,%.2f\n', T');
fclose(fid);

f = figure('Name', 'SNR experiment', 'Color', 'w', 'Position', [80 80 1150 420]);
subplot(1,3,1);
plot(m1in, m1out, 'o-', 'LineWidth', 1.5); hold on;
plot(m1in, m1in, 'k--'); hold off; grid on;
xlabel('Input SNR (dB)'); ylabel('Output SNR (dB)');
title('Mode 1: noise reduction'); legend('After cleaning', 'No processing', 'Location', 'northwest');
subplot(1,3,2);
plot(snrList, m1acc, 'o-', 'LineWidth', 1.5); hold on;
plot(snrList, m1dia, 's-', 'LineWidth', 1.5); hold off; grid on; ylim([0 105]);
xlabel('Input SNR (dB)'); ylabel('%');
title('Mode 1: who is speaking'); legend('Speaker ID accuracy', 'Overall diarization', 'Location', 'southeast');
subplot(1,3,3);
plot(snrList, m2mic, 'o-', snrList, m2ica, 's-', snrList, m2fin, 'd-', 'LineWidth', 1.5); grid on;
xlabel('Input SNR (dB)'); ylabel('SNR of each voice (dB)');
title('Mode 2: separation of overlapping voices');
legend('Best single mic', 'After ICA', 'After ICA + denoise', 'Location', 'northwest');
saveas(f, fullfile(outDir, 'experiment_snr.png'));
fprintf('\n  SNR   M1_in  M1_out  M1_gain  M1_ID%%  M1_diar%%  M2_mic  M2_ICA  M2_final\n');
fprintf('%5g  %6.1f  %6.1f  %7.1f  %6.1f  %8.1f  %6.1f  %6.1f  %8.1f\n', T');
fprintf('\nSaved: results/experiment_snr.csv and results/experiment_snr.png\n');
