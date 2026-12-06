function say(cfg, varargin)
%SAY  fprintf that stays quiet when cfg.verbose is false.
if cfg.verbose, fprintf(varargin{:}); end
end
