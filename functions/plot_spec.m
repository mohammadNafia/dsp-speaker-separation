function plot_spec(x, fs, ttl)
%PLOT_SPEC  Draw a spectrogram (our own STFT) in the current axes.
[P, t, f] = dsp_spectrogram(x, fs, 512, 128);
imagesc(t, f/1000, P); axis xy;
mx = max(P(:)); caxis([mx-70 mx]);
ylim([0 min(5, fs/2000)]);
ylabel('kHz'); xlabel('Time (s)'); title(ttl);
colormap(gca, 'jet');
end
