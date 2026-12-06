function plot_mode2(R)
%PLOT_MODE2  Figures for mode 2.
fs = R.fs; C = speaker_colors(); d = R.cfg.outDir;
if ~exist(d, 'dir'), mkdir(d); end
t = (0:size(R.X,2)-1)/fs + (R.start-1)/fs;

% ---- Figure 1: microphones before and after alignment --------------------
f1 = figure('Name', 'Mode 2 - Microphones', 'Color', 'w', 'Position', [60 60 1100 650]);
subplot(2,1,1); hold on;
for m = 1:3
    x = R.mics{m}(1:min(end, round(1.5*fs)));
    plot((0:numel(x)-1)/fs, x/max(abs(x)) + 2.2*(3-m));
end
hold off; grid on; set(gca, 'YTick', []); xlabel('Time (s)');
title('Raw recordings (first 1.5 s) - each phone started at a different time');
legend('Mic 1', 'Mic 2', 'Mic 3', 'Location', 'eastoutside');
subplot(2,1,2); hold on;
for m = 1:3
    x = [zeros(max(R.lags(m),0),1); R.mics{m}(1+max(-R.lags(m),0):end)];
    x = x(1:min(end, round(1.5*fs)));
    plot((0:numel(x)-1)/fs, x/max(abs(x)) + 2.2*(3-m));
end
hold off; grid on; set(gca, 'YTick', []); xlabel('Time (s)');
title(sprintf('After cross-correlation alignment (offsets: %.0f ms, %.0f ms)', 1000*R.lags(2)/fs, 1000*R.lags(3)/fs));
legend('Mic 1', 'Mic 2', 'Mic 3', 'Location', 'eastoutside');
saveas(f1, fullfile(d, 'mode2_fig1_alignment.png'));

% ---- Figure 2: mixtures vs separated voices ------------------------------
f2 = figure('Name', 'Mode 2 - ICA separation', 'Color', 'w', 'Position', [80 80 1200 800]);
for k = 1:3
    subplot(3,3,3*k-2);
    plot(t, R.X(k,:), 'Color', [0.5 0.5 0.5]); grid on; xlim([t(1) t(end)]);
    title(sprintf('Mic %d (everyone mixed)', k));
    subplot(3,3,3*k-1);
    plot(t, R.Sd(k,:), 'Color', C(k,:)); grid on; xlim([t(1) t(end)]);
    ttl = sprintf('Person %d after ICA + denoise', k);
    if isfield(R.metrics, 'snrFinal'), ttl = sprintf('%s (%.1f dB)', ttl, R.metrics.snrFinal(k)); end
    title(ttl);
    subplot(3,3,3*k);
    plot_spec(R.Sd(k,:)', fs, sprintf('Person %d spectrogram, f0 = %.0f Hz', k, R.f0(k)));
end
saveas(f2, fullfile(d, 'mode2_fig2_separation.png'));

% ---- Figures 3..5: for each person, the closest microphone vs the result --
% (what was removed = the other people + the noise)
for k = 1:3
    c = abs(R.X * R.Sd(k,:)');
    [~, m] = max(c);
    before = R.X(m,:)'; after = R.Sd(k,:)';
    a = (after' * before) / max(after' * after, eps);    % match the loudness
    plot_compare(before, a*after, fs, sprintf('Mode 2 - Person %d vs mic %d', k, m), ...
        fullfile(d, sprintf('mode2_fig%d_before_after_person_%d.png', k+2, k)), ...
        'Removed (other people + noise)');
end
end
