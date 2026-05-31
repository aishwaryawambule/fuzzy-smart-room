% part2_ga_tune.m  ----------------------------------------------------------
% Part 2: tune the membership-function centres of the Part-1 FLC with a
% real-coded genetic algorithm so its outputs match an expert comfort
% dataset.  Keeps the rule base and FLC structure fixed.  Produces:
%   figures/fig_ga_convergence.png
%   figures/fig_ga_predictions.png
%   data/ga_report.mat , data/ga_report.csv
%
% Run from matlab/ :  octave --no-gui part2_ga_tune.m
% ---------------------------------------------------------------------------
pkg load fuzzy-logic-toolkit
addpath('flc'); addpath('opt'); addpath('util');
graphics_toolkit('qt'); set(0,'defaultfigurevisible','off');
FIG = '../figures'; DAT = '../data'; ensure_dirs(FIG, DAT);

[c0, meta] = default_centres();
[X, Yt, c_expert] = expert_targets(30);

% chromosome bounds: each of the 21 centres lies in its variable's universe
lb = zeros(1,21); ub = zeros(1,21);
for v = 1:7
  rng = meta.range{v}; idx = (v-1)*3 + (1:3);
  lb(idx) = rng(1); ub(idx) = rng(2);
end

fitness = @(c) flc_nmse(c, X, Yt);
F0 = fitness(c0);                          % baseline (hand-designed) FLC

rand('seed',42); randn('seed',42);
opts = struct('popSize',30,'maxGen',30,'alpha',0.3,'pc',0.9, ...
              'mutProb',0.1,'mutScale',0.05,'eliteN',2, ...
              'seedX', c0, 'verbose', true);    % seed default so GA can only improve
printf('Running GA to tune 21 MF centres (baseline F0 = %.6f)...\n', F0);
[cstar, Fstar, hist] = ga_optimize(fitness, lb, ub, opts);
imp = 100 * (F0 - Fstar) / F0;
printf('\nBaseline NMSE  F0 = %.6f\n', F0);
printf('Tuned    NMSE  F* = %.6f\n', Fstar);
printf('Relative improvement = %.1f%%\n', imp);

% --- convergence figure -----------------------------------------------------
figure('position',[80 80 760 520]);
plot(1:numel(hist), hist, '-o', 'color',[0 0.45 0.74], 'linewidth',1.8, ...
     'markersize',4, 'markerfacecolor',[0 0.45 0.74]); hold on;
plot([1 numel(hist)], [F0 F0], 'r--', 'linewidth',1.5);
grid on; xlabel('generation'); ylabel('best fitness (NMSE)');
legend({'GA best-so-far','hand-designed baseline F_0'}, 'location','northeast');
title(sprintf('GA convergence (improvement %.1f%%)', imp));
save_png(FIG, 'fig_ga_convergence.png');

% --- predicted vs target scatter (default vs tuned) ------------------------
Yd = eval_flc(build_smartroom_fis(c0),    X);   % default predictions
Ys = eval_flc(build_smartroom_fis(cstar), X);   % tuned predictions
figure('position',[80 80 760 600]);
plot([0 100],[0 100],'k:','linewidth',1); hold on; grid on;
hd = plot(Yt(:), Yd(:), 'o', 'color',[0.6 0.6 0.6], 'markersize',5);
hs = plot(Yt(:), Ys(:), 's', 'color',[0 0.45 0.74], 'markerfacecolor',[0.4 0.7 1], 'markersize',5);
axis([0 100 0 100]); axis square;
xlabel('expert target (%)'); ylabel('FLC output (%)');
legend([hd hs], {sprintf('default (NMSE %.4f)',F0), sprintf('GA-tuned (NMSE %.4f)',Fstar)}, ...
       'location','northwest');
title('Predicted vs target: heater, fan, dimmer pooled');
save_png(FIG, 'fig_ga_predictions.png');

% --- save results -----------------------------------------------------------
save('-mat', fullfile(DAT,'ga_report.mat'), 'c0','cstar','c_expert','F0','Fstar','hist','imp','X','Yt');
fid = fopen(fullfile(DAT,'ga_report.csv'),'w');
fprintf(fid,'metric,value\n');
fprintf(fid,'baseline_nmse,%.6f\n', F0);
fprintf(fid,'tuned_nmse,%.6f\n', Fstar);
fprintf(fid,'improvement_percent,%.2f\n', imp);
fprintf(fid,'chromosome_length,%d\n', numel(c0));
fprintf(fid,'population,%d\n', opts.popSize);
fprintf(fid,'generations,%d\n', opts.maxGen);
fclose(fid);
printf('Wrote %s and ga_report.mat\n', fullfile(DAT,'ga_report.csv'));

assert(Fstar <= F0 + 1e-12, 'GA must not be worse than the seeded baseline');
printf('PART2_DONE\n');
