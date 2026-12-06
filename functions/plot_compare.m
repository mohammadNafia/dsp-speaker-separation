function plot_compare(before, after, fs, label, file, removedName)
%PLOT_COMPARE  Before vs after cleaning, and what was removed.
%   removed = before - after   (everything the filters took away = noise)
%   Row 1: both waveforms on top of each other (whole recording)
%   Row 2: zoom on 2 seconds of speech  |  the removed noise alone
%   Row 3: average spectrum of before / after / removed noise
if nargin < 6, removedName = 'Removed noise'; end
before = before(:); after = after(:);
n = min(numel(before), numel(after)); before = before(1:n); after = after(1:n);
removed = before - after;
t = (0:n-1)'/fs;
f = figure('Name', ['Before vs after - ' label], 'Color', 'w', 'Position', [120 60 1150 800]);

subplot(3,2,[1 2]);
plot(t, before, 'Color', [0.65 0.65 0.65]); hold on;
plot(t, after, 'Color', [0.05 0.45 0.35]); hold off; grid on; xlim([0 t(end)]);
legend('Before (noisy)', 'After (cleaned)', 'Location', 'northeast');
ylabel('Amplitude'); xlabel('Time (s)');
title(sprintf('%s - whole recording', label));

% zoom: the 2 s window with the most energy in the cleaned signal
w = min(n, 2*fs);
e = conv(after.^2, ones(w,1), 'valid');
[~, i0] = max(e); idx = i0:i0+w-1;
subplot(3,2,3);
plot(t(idx), before(idx), 'Color', [0.65 0.65 0.65]); hold on;
plot(t(idx), after(idx), 'Color', [0.05 0.45 0.35]); hold off; grid on;
xlim([t(idx(1)) t(idx(end))]); xlabel('Time (s)'); ylabel('Amplitude');
title('Zoom on 2 s of speech');

subplot(3,2,4);
plot(t, removed, 'Color', [0.80 0.25 0.20]); grid on; xlim([0 t(end)]);
ylim(get(subplot(3,2,3), 'YLim'));
xlabel('Time (s)'); ylabel('Amplitude');
title(sprintf('%s (before - after), %.1f %% of the energy', removedName, 100*sum(removed.^2)/max(sum(before.^2), eps)));

subplot(3,2,[5 6]);
N = 1024; fr = (0:N/2)'*fs/N;
spec = @(x) 10*log10(mean(abs(dsp_stft(x, N, N/2)).^2, 2) + 1e-12);
plot(fr, spec(before), 'Color', [0.55 0.55 0.55], 'LineWidth', 1.2); hold on;
plot(fr, spec(after), 'Color', [0.05 0.45 0.35], 'LineWidth', 1.2);
plot(fr, spec(removed), 'Color', [0.80 0.25 0.20], 'LineWidth', 1); hold off;
grid on; xlim([0 fs/2]); xlabel('Frequency (Hz)'); ylabel('Power (dB)');
legend('Before', 'After', removedName, 'Location', 'northeast');
title('Average spectrum (DFT) - what the filters kept and what they removed');

if nargin >= 5 && ~isempty(file)
    saveas(f, file);
end
end
