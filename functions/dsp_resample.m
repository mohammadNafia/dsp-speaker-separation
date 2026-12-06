function y = dsp_resample(x, fsIn, fsOut)
%DSP_RESAMPLE  Change sampling rate: anti-aliasing low-pass + interpolation.
%   Before reducing fs we MUST remove content above the new Nyquist
%   frequency (fsOut/2), otherwise it folds back = aliasing.
x = x(:);
if fsIn == fsOut, y = x; return; end
if fsOut < fsIn
    h = dsp_fir('low', 0.45*fsOut, fsIn, 256);
    x = dsp_filter(h, x);
end
tIn  = (0:length(x)-1)' / fsIn;
tOut = (0:1/fsOut:tIn(end))';
y = interp1(tIn, x, tOut, 'linear');
end
