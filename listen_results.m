%% Listen again to the results of the LAST run (even after restarting MATLAB)
%  Plays: before cleaning / after cleaning / removed noise / each person,
%  and can redraw the before-vs-after comparison figure.
clc;
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'functions'));
f = fullfile(here, 'results', 'last_run.mat');
if ~exist(f, 'file')
    error('No saved run found. Run main.m first.');
end
load(f, 'R');
fprintf('Loaded the last run (%s).\n', f);
if isfield(R, 'den')
    plot_compare(R.noisy, R.den, R.fs, 'Mode 1', '');
end
listen_menu(R);
