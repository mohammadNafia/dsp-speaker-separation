function [names, sigs] = result_signals(R)
%RESULT_SIGNALS  Every listenable signal of a result, in a fixed order.
%   The first two are always "before" and "after" (used by compare).
names = {}; sigs = {};
if isfield(R, 'den')          % ---- mode 1
    names{end+1} = 'BEFORE cleaning (input of the system)'; sigs{end+1} = R.noisy;
    names{end+1} = 'AFTER cleaning (all speakers)';         sigs{end+1} = R.den;
    names{end+1} = 'Removed noise only (before - after)';  sigs{end+1} = R.removed;
    if ~isinf(R.cfg.snr)
        names{end+1} = 'Original recording without the added noise'; sigs{end+1} = R.clean;
    end
    for s = 1:size(R.tracks, 2)
        names{end+1} = sprintf('Person %d only (pitch %.0f Hz)', s, R.f0person(s)); %#ok<AGROW>
        sigs{end+1} = R.tracks(:, s); %#ok<AGROW>
    end
else                          % ---- mode 2
    names{end+1} = 'BEFORE: microphone 1 (everyone mixed)'; sigs{end+1} = R.X(1,:)';
    names{end+1} = 'AFTER: all separated voices together';  sigs{end+1} = sum(R.Sd ./ max(abs(R.Sd), [], 2), 1)';
    names{end+1} = 'Microphone 2'; sigs{end+1} = R.X(2,:)';
    names{end+1} = 'Microphone 3'; sigs{end+1} = R.X(3,:)';
    for s = 1:size(R.Sd, 1)
        names{end+1} = sprintf('Person %d only (pitch %.0f Hz)', s, R.f0(s)); %#ok<AGROW>
        sigs{end+1} = R.Sd(s,:)'; %#ok<AGROW>
    end
    for s = 1:size(R.Sd, 1)
        names{end+1} = sprintf('Person %d - noise removed by spectral subtraction', s); %#ok<AGROW>
        sigs{end+1} = (R.S(s,:) - R.Sd(s,:))'; %#ok<AGROW>
    end
end
end
