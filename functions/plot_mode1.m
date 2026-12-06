function plot_mode1(R)
%PLOT_MODE1  Figures for mode 1.
fs = R.fs; t = (0:numel(R.den)-1)'/fs; C = speaker_colors(); nS = size(R.tracks,2);
d = R.cfg.outDir; if ~exist(d, 'dir'), mkdir(d); end

% ---- Figure 1: noise reduction -------------------------------------------
f1 = figure('Name', 'Mode 1 - Noise reduction', 'Color', 'w', 'Position', [60 60 1100 750]);
subplot(4,1,1); plot(t, R.noisy, 'Color', [0.55 0.55 0.55]); grid on; xlim([0 t(end)]);
title(sprintf('Noisy recording (SNR = %.1f dB)', R.metrics.snrIn)); ylabel('Amplitude');
subplot(4,1,2); plot(t, R.den, 'Color', [0.05 0.45 0.35]); grid on; xlim([0 t(end)]);
title(sprintf('After band-pass + spectral subtraction (SNR = %.1f dB, gain %+.1f dB)', ...
    R.metrics.snrOut, R.metrics.snrGain)); ylabel('Amplitude');
subplot(4,1,3); plot_spec(R.noisy, fs, 'Spectrogram - noisy');
subplot(4,1,4); plot_spec(R.den,   fs, 'Spectrogram - cleaned');
saveas(f1, fullfile(d, 'mode1_fig1_noise_reduction.png'));

% ---- Figure 2: who speaks when -------------------------------------------
f2 = figure('Name', 'Mode 1 - Who is speaking', 'Color', 'w', 'Position', [80 80 1100 700]);
subplot(3,1,1); hold on;
plot(t, R.den, 'Color', [0.8 0.8 0.8]);
for k = 1:size(R.turns,1)
    idx = R.turns(k,1):R.turns(k,2);
    plot(t(idx), R.den(idx), 'Color', C(R.turns(k,3),:));
end
hold off; grid on; xlim([0 t(end)]); ylabel('Amplitude');
title('Cleaned signal coloured by detected speaker');
subplot(3,1,2); hold on;
for k = 1:size(R.turns,1)
    s = R.turns(k,3);
    fill(t([R.turns(k,1) R.turns(k,2) R.turns(k,2) R.turns(k,1)])', [1.1 1.1 1.9 1.9], C(s,:), 'EdgeColor', 'none');
    text(t(R.turns(k,1)), 1.5, sprintf(' P%d', s), 'Color', 'w', 'FontWeight', 'bold');
end
if ~isempty(R.truth) && isfield(R.metrics, 'speakerAccuracy')
    L = R.truth.labels; k = 1;
    while k <= numel(L)
        if L(k) > 0
            j = k; while j < numel(L) && L(j+1) == L(k), j = j + 1; end
            fill(t([k j j k])', [0.1 0.1 0.9 0.9], C(L(k),:), 'EdgeColor', 'none', 'FaceAlpha', 0.5);
            k = j + 1;
        else
            k = k + 1;
        end
    end
    set(gca, 'YTick', [0.5 1.5], 'YTickLabel', {'Ground truth', 'Detected'});
    title(sprintf('Speaker timeline (speaker ID accuracy %.1f %%)', R.metrics.speakerAccuracy));
else
    set(gca, 'YTick', 1.5, 'YTickLabel', {'Detected'});
    title('Speaker timeline');
end
ylim([0 2]); xlim([0 t(end)]); hold off;
subplot(3,1,3);
plot(R.vinfo.frameTime, R.vinfo.energy_dB, 'k'); hold on;
plot([0 t(end)], [R.vinfo.threshold R.vinfo.threshold], 'r--', 'LineWidth', 1.2); hold off;
grid on; xlim([0 t(end)]); xlabel('Time (s)'); ylabel('Energy (dB)');
title('Voice activity detection: short-time energy and threshold');
legend('Frame energy', 'Threshold', 'Location', 'southeast');
saveas(f2, fullfile(d, 'mode1_fig2_who_speaks.png'));

% ---- Figure 3: each person ---------------------------------------------
f3 = figure('Name', 'Mode 1 - Each person', 'Color', 'w', 'Position', [100 100 1100 230*nS]);
for s = 1:nS
    x = R.tracks(:,s);
    subplot(nS, 2, 2*s-1);
    plot(t, x, 'Color', C(s,:)); grid on; xlim([0 t(end)]); ylabel('Amplitude');
    title(sprintf('Person %d - isolated & cleaned track', s));
    if s == nS, xlabel('Time (s)'); end
    subplot(nS, 2, 2*s);
    xs = x(x ~= 0);
    if numel(xs) > 1024
        [S, ~] = dsp_stft(xs, 1024, 512);
        Pm = 10*log10(mean(abs(S).^2, 2) + 1e-12);
        f = (0:512)'*fs/1024;
        plot(f, Pm, 'Color', C(s,:)); hold on;
        f0 = R.f0person(s);
        if ~isnan(f0)
            yl = [min(Pm) max(Pm)];
            for h = 1:5
                plot([h*f0 h*f0], yl, ':', 'Color', [0.3 0.3 0.3]);
            end
        end
        hold off; xlim([0 2000]); grid on;
    end
    title(sprintf('Average spectrum - pitch f0 = %.0f Hz (dotted: harmonics)', R.f0person(s)));
    ylabel('dB'); if s == nS, xlabel('Frequency (Hz)'); end
end
saveas(f3, fullfile(d, 'mode1_fig3_each_person.png'));

% ---- Figure 4: before vs after cleaning ---------------------------------
plot_compare(R.noisy, R.den, fs, 'Mode 1', fullfile(d, 'mode1_fig4_before_after.png'));
end
