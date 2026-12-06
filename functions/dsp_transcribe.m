function txt = dsp_transcribe(x, fs, method, lang)
%DSP_TRANSCRIBE  Optional speech-to-text for one speaker turn.
%   method = 'none'    -> no transcription
%            'matlab'  -> speech2text (Audio Toolbox, R2022b+, wav2vec 2.0,
%                         English only, works offline)
%            'whisper' -> OpenAI Whisper running LOCALLY through Python
%                         (supports Arabic, offline after first model download)
%                         needs:  pip install openai-whisper
txt = '';
if nargin < 3 || strcmpi(method, 'none'), return; end
if nargin < 4, lang = 'ar'; end
try
    switch lower(method)
        case 'matlab'
            txt = char(speech2text(x(:), fs));
        case 'whisper'
            here = fileparts(mfilename('fullpath'));
            py = fullfile(here, 'transcribe_whisper.py');
            wav = [tempname '.wav']; out = [tempname '.txt'];
            audiowrite(wav, x(:)/max(abs(x)+eps)*0.9, fs);
            cmd = sprintf('python "%s" "%s" "%s" %s', py, wav, out, lang);
            [st, msg] = system(cmd);
            if st ~= 0
                cmd = strrep(cmd, 'python ', 'python3 ');
                [st, msg] = system(cmd);
            end
            if st == 0 && exist(out, 'file')
                fid = fopen(out, 'r', 'n', 'UTF-8');
                txt = strtrim(fread(fid, '*char')');
                fclose(fid); delete(out);
            else
                warning('Whisper failed: %s', msg);
            end
            if exist(wav, 'file'), delete(wav); end
    end
catch err
    warning('Transcription skipped: %s', err.message);
end
end
