% run_all.m  -----------------------------------------------------------------
% Master driver for Task 2.  Reproduces every result, figure and data file
% end-to-end.  Run from the matlab/ directory:
%
%     cd matlab
%     octave --no-gui run_all.m
%
% Developed and executed in GNU Octave with the fuzzy-logic-toolkit.  The
% fuzzy controller uses the classic Fuzzy Logic Toolbox API
% (newfis/addvar/addmf/addrule/evalfis/writefis), which also exists in
% MATLAB, and smartroom.fis opens directly in MATLAB's Fuzzy Logic Designer.
% The driver/utility scripts use a few Octave conveniences (printf,
% source(), rows()) that would need trivial substitution (fprintf, run(),
% size(...,1)) to run under MATLAB.
%
% Determinism: each part sets its own random seeds (Part 2 seeds the GA at
% 42 and the expert dataset at 7; Part 3 uses a distinct seed per run), so
% the whole pipeline is reproducible.
% ---------------------------------------------------------------------------
addpath('flc'); addpath('cec'); addpath('opt'); addpath('util');

printf('=====================================================\n');
printf(' Task 2 - Fuzzy Logic Optimised Controller : full run\n');
printf('=====================================================\n\n');

printf('>>> Part 1: FLC design, components and behaviour\n');
source('part1_flc_demo.m');
clearvars -except *;

printf('\n>>> Part 2: GA tuning of the membership functions\n');
source('part2_ga_tune.m');
clearvars -except *;

printf('\n>>> Part 3: GA vs PSO on CEC''2005 benchmarks\n');
source('part3_cec_compare.m');

printf('\n=====================================================\n');
printf(' Done.  Figures in ../figures, data in ../data,\n');
printf(' FIS saved to flc/smartroom.fis\n');
printf('=====================================================\n');
