function v = ask(prompt, default, isText)
%ASK  Read a value from the Command Window; ENTER keeps the default.
if nargin < 3, isText = false; end
if isText
    s = input(sprintf('%s [%s]: ', prompt, default), 's');
    if isempty(s), v = default; else, v = s; end
else
    s = input(sprintf('%s [%s]: ', prompt, num2str(default)), 's');
    if isempty(s), v = default; else, v = str2double(s); end
    if isnan(v), v = default; end
end
end
