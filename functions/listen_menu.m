function listen_menu(R)
%LISTEN_MENU  Listen to any result again, as many times as you want.
%   Works for mode 1 and mode 2 results (variable R), e.g.:
%       listen_menu(R)
%   Or after closing MATLAB:  run listen_results.m  (loads the last run).
fs = R.fs;
[names, sigs] = result_signals(R);
player = [];
while true
    fprintf('\n=============== LISTEN ===============\n');
    for k = 1:numel(names)
        fprintf('  %2d) %s  (%.1f s)\n', k, names{k}, numel(sigs{k})/fs);
    end
    fprintf('   c) compare: before then after\n');
    fprintf('   s) stop playback\n');
    fprintf('   0) exit\n');
    c = strtrim(input('Choice: ', 's'));
    if isempty(c), continue; end
    if strcmp(c, '0'), stop_p(player); break; end
    if strcmpi(c, 's'), stop_p(player); continue; end
    if strcmpi(c, 'c')
        stop_p(player);
        fprintf('  Playing BEFORE ...\n');
        p = audioplayer(nrm(sigs{1}), fs); playblocking(p);
        pause(0.5);
        fprintf('  Playing AFTER ...\n');
        p = audioplayer(nrm(sigs{2}), fs); playblocking(p);
        continue;
    end
    k = str2double(c);
    if isnan(k) || k < 1 || k > numel(names) || k ~= round(k)
        fprintf('  Type a number from the list.\n'); continue;
    end
    stop_p(player);
    x = sigs{k};
    if ~any(x), fprintf('  This track is empty (nobody was detected for it).\n'); continue; end
    player = audioplayer(nrm(x), fs);
    play(player);
    fprintf('  Playing: %s   (type s to stop)\n', names{k});
end
end

function stop_p(p)
if ~isempty(p)
    try, stop(p); catch, end
end
end

function y = nrm(x)
x = x(:); y = 0.9 * x / max(abs(x) + eps);
end
