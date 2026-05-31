% part3_cec_compare.m  -------------------------------------------------------
% Part 3: compare a real-coded Genetic Algorithm against Particle Swarm
% Optimisation on two CEC'2005 benchmark functions (F1 Shifted Sphere,
% F6 Shifted Rosenbrock) at D=2 and D=10.  Each (function, D, optimiser)
% cell is run 15 times with independent seeds; we report mean, std, best and
% worst, plus mean best-so-far convergence curves.  Produces:
%   data/cec_results.csv
%   figures/fig_cec_convergence.png
%
% Run from matlab/ :  octave --no-gui part3_cec_compare.m
% ---------------------------------------------------------------------------
addpath('cec'); addpath('opt'); addpath('util');
graphics_toolkit('qt'); set(0,'defaultfigurevisible','off');
FIG = '../figures'; DAT = '../data'; ensure_dirs(FIG, DAT);

NRUNS  = 15;
POP    = 30;
funcs  = {'F1 Sphere', @cec_f1_sphere; 'F6 Rosenbrock', @cec_f6_rosenbrock};
Dims   = [2 10];
budget = containers.Map({2,10}, {3000, 6000});   % function-evaluation budget

rows_out = {};                 % collected stats rows for CSV
curves   = struct();           % convergence curves, keyed by cell
cellid = 0;

for fi = 1:rows(funcs)
  fname = funcs{fi,1}; fh = funcs{fi,2};
  for D = Dims
    o  = cec_shift(D);
    lb = -100*ones(1,D); ub = 100*ones(1,D);
    fobj = @(x) fh(x, o);
    gens = round(budget(D) / POP);     % equal FE budget for GA and PSO

    gaOpts  = struct('popSize',POP,'maxGen',gens,'alpha',0.3,'pc',0.9, ...
                     'mutProb',0.1,'mutScale',0.05,'eliteN',2);
    psoOpts = struct('swarm',POP,'maxIter',gens,'w0',0.9,'w1',0.4, ...
                     'c1',1.5,'c2',1.5,'vclamp',0.2);

    gaBest = zeros(1,NRUNS); psoBest = zeros(1,NRUNS);
    gaHist = zeros(NRUNS,gens); psoHist = zeros(NRUNS,gens);

    for r = 1:NRUNS
      rand('seed', 1000 + 17*r + D); randn('seed', 2000 + 17*r + D);
      [~, fg, hg] = ga_optimize(fobj, lb, ub, gaOpts);
      rand('seed', 5000 + 17*r + D); randn('seed', 6000 + 17*r + D);
      [~, fp, hp] = pso_optimize(fobj, lb, ub, psoOpts);
      gaBest(r) = fg;  gaHist(r,:)  = hg;
      psoBest(r) = fp; psoHist(r,:) = hp;
    end

    rows_out(end+1,:) = {fname, D, 'GA',  mean(gaBest),  std(gaBest),  min(gaBest),  max(gaBest)};
    rows_out(end+1,:) = {fname, D, 'PSO', mean(psoBest), std(psoBest), min(psoBest), max(psoBest)};
    printf('%-14s D=%2d  GA mean=%.3e (std %.2e)  PSO mean=%.3e (std %.2e)\n', ...
           fname, D, mean(gaBest), std(gaBest), mean(psoBest), std(psoBest));

    cellid = cellid + 1;
    curves(cellid).name = sprintf('%s, D=%d', fname, D);
    curves(cellid).ga   = mean(gaHist, 1);
    curves(cellid).pso  = mean(psoHist, 1);
  end
end

% --- write results CSV ------------------------------------------------------
fid = fopen(fullfile(DAT,'cec_results.csv'),'w');
fprintf(fid,'function,D,optimiser,mean,std,best,worst\n');
for i = 1:rows(rows_out)
  fprintf(fid,'%s,%d,%s,%.6e,%.6e,%.6e,%.6e\n', rows_out{i,:});
end
fclose(fid);
printf('Wrote %s\n', fullfile(DAT,'cec_results.csv'));

% --- convergence figure (4 cells, log-y) ------------------------------------
figure('position',[60 60 1100 760]);
for k = 1:numel(curves)
  subplot(2,2,k); hold on; grid on;
  semilogy(1:numel(curves(k).ga),  max(curves(k).ga,  1e-300), '-',  'color',[0.85 0.16 0.16],'linewidth',1.8);
  semilogy(1:numel(curves(k).pso), max(curves(k).pso, 1e-300), '--', 'color',[0 0.45 0.74],'linewidth',1.8);
  set(gca,'yscale','log');
  xlabel('generation'); ylabel('mean best-so-far');
  title(curves(k).name);
  legend({'GA','PSO'}, 'location','northeast');
end
save_png(FIG, 'fig_cec_convergence.png');
printf('PART3_DONE\n');
