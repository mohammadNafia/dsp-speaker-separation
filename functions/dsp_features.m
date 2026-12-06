function v = dsp_features(x, fs)
%DSP_FEATURES  "Voice fingerprint" vector of a speech segment:
%   v = [ 12*log2(f0)  ,  mean MFCC(2..13) ]
%   - f0 (pitch) in semitones: how high/low the voice is.
%   - MFCC: the timbre / shape of the spectrum.
f0 = dsp_pitch(x, fs);
[C, e] = dsp_mfcc(x, fs, 13);
keep = e > 0.1*dsp_percentile(e, 90);
if ~any(keep), keep = true(size(e)); end
mf = mean(C(keep, 2:13), 1);
if isnan(f0), p = NaN; else, p = 12*log2(f0); end
v = [p, mf];
end
