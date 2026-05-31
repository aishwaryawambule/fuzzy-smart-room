% part1_flc_demo.m  ---------------------------------------------------------
% Part 1: build the smart-room FLC, document its components, and analyse its
% output behaviour.  Produces:
%   figures/fig_mf_default.png      membership functions (7 variables)
%   figures/fig_fis_diagram.png     FIS component/structure diagram
%   figures/fig_surface_heater.png  control surface heater(temp,activity)
%   figures/fig_surface_fan.png     control surface fan(temp,humidity)
%   figures/fig_surface_dimmer.png  control surface dimmer(light,activity)
%   figures/fig_rule_activation.png aggregated outputs at one scenario
%   data/scenarios.csv              behaviour over 8 operational scenarios
%
% Run from the matlab/ directory:  octave --no-gui part1_flc_demo.m
% ---------------------------------------------------------------------------
pkg load fuzzy-logic-toolkit
addpath('flc'); addpath('util');
graphics_toolkit('qt'); set(0,'defaultfigurevisible','off');
FIG = '../figures'; DAT = '../data';
ensure_dirs(FIG, DAT);

fis = build_smartroom_fis();
[c, meta] = default_centres();
writefis(fis, 'flc/smartroom.fis');
printf('Built smart-room FIS: %d inputs, %d outputs, %d rules\n', ...
       numel(fis.input), numel(fis.output), numel(fis.rule));

% --- 0. Coverage check: every input in the 4-D box must yield a finite
%        output (i.e. at least one rule always fires).  Dense 9^4 sweep.
[Tg,Hg,Lg,Ag] = ndgrid(linspace(0,40,9), linspace(0,100,9), ...
                       linspace(0,1000,9), linspace(0,10,9));
Xcov = [Tg(:) Hg(:) Lg(:) Ag(:)];
Ycov = eval_flc(fis, Xcov);
nbad = sum(any(~isfinite(Ycov), 2));
printf('Coverage sweep: %d grid points, %d non-finite outputs\n', rows(Xcov), nbad);
assert(nbad == 0, 'every input must produce a finite output');

% --- 1. Membership functions ------------------------------------------------
figure('position',[80 80 1150 720]);
cols = {[0 0.45 0.74],[0.20 0.63 0.17],[0.85 0.16 0.16]};
lab  = {'low','med','high'};
for v = 1:7
  subplot(3,3,v); hold on;
  rng = meta.range{v}; xx = linspace(rng(1), rng(2), 400);
  if v <= 4, var = fis.input(v); else var = fis.output(v-4); end
  for k = 1:3
    mu = evalmf(xx, var.mf(k).params, 'trimf');
    plot(xx, mu, 'color', cols{k}, 'linewidth', 1.8);
  end
  xlim(rng); ylim([0 1.08]); grid on;
  title(sprintf('%s [%g, %g]', meta.names{v}, rng(1), rng(2)));
  if v == 1, legend(lab,'location','southoutside','orientation','horizontal'); end
end
save_png(FIG, 'fig_mf_default.png');

% --- 2. FIS component/structure diagram ------------------------------------
figure('position',[80 80 900 520]); axis([0 10 0 8]); axis off; hold on;
inNames  = {'temperature','humidity','light','activity'};
outNames = {'heater','fan','dimmer'};
% central engine box
rectangle('position',[4 2.6 2 2.8],'curvature',0.1,'facecolor',[0.92 0.94 1.0],'edgecolor',[0 0.2 0.6],'linewidth',1.5);
text(5,4.0,sprintf('Mamdani FIS\n21 rules\nmin / max\ncentroid'),'horizontalalignment','center','fontsize',11,'fontweight','bold');
for i = 1:4
  yy = 6.6 - (i-1)*1.4;
  rectangle('position',[0.4 yy-0.4 2.2 0.8],'curvature',0.3,'facecolor',[0.95 0.97 0.9]);
  text(1.5, yy, inNames{i}, 'horizontalalignment','center','fontsize',10);
  line([2.6 4],[yy 4],'color',[0.3 0.3 0.3]);
  plot(4,4 + (yy-4)*0.0,'.');  % anchor
end
for o = 1:3
  yy = 5.6 - (o-1)*1.4;
  rectangle('position',[7.4 yy-0.4 2.2 0.8],'curvature',0.3,'facecolor',[1.0 0.95 0.9]);
  text(8.5, yy, outNames{o}, 'horizontalalignment','center','fontsize',10);
  line([6 7.4],[4 yy],'color',[0.3 0.3 0.3]);
end
text(5,7.4,'Smart-Room Fuzzy Logic Controller','horizontalalignment','center','fontsize',13,'fontweight','bold');
text(1.5,7.4,'INPUTS (sensors)','horizontalalignment','center','fontsize',9,'color',[0.2 0.4 0.1]);
text(8.5,6.6,'OUTPUTS (actuators)','horizontalalignment','center','fontsize',9,'color',[0.6 0.3 0.1]);
save_png(FIG, 'fig_fis_diagram.png');

% --- 3. Control surfaces ----------------------------------------------------
% defaults used for the non-swept inputs
def = struct('temperature',22,'humidity',50,'light',400,'activity',5);

surf_plot(fis, 1, 4, def, 'heater', 1, FIG, 'fig_surface_heater.png');   % heater(temp,act)
surf_plot(fis, 1, 2, def, 'fan',    2, FIG, 'fig_surface_fan.png');      % fan(temp,hum)
surf_plot(fis, 3, 4, def, 'dimmer', 3, FIG, 'fig_surface_dimmer.png');   % dimmer(light,act)

% --- 4. Rule-activation snapshot -------------------------------------------
xs = [14 40 200 7];   % cold winter morning, awake occupant (matches Table scenario)
figure('position',[80 80 1150 380]);
onames = {'heater','fan','dimmer'};
crispvals = zeros(1,3);
for o = 1:3
  [yy, mu, crisp] = aggregate_output(fis, xs, o);
  crispvals(o) = crisp;
  subplot(1,3,o); hold on; grid on;
  % faint individual output MFs
  for k = 1:3
    plot(yy, evalmf(yy, fis.output(o).mf(k).params,'trimf'), 'color',[0.8 0.8 0.8]);
  end
  area(yy, mu, 'facecolor',[0.6 0.75 0.95], 'edgecolor',[0 0.25 0.6]);
  plot([crisp crisp],[0 1.05],'r--','linewidth',1.6);
  text(crisp, 1.0, sprintf(' %.1f%%', crisp), 'color','r','fontweight','bold');
  xlim(fis.output(o).range); ylim([0 1.08]);
  title(sprintf('%s (aggregated)', onames{o})); xlabel('%');
end
sgtitle_compat(sprintf('Rule activation @ T=14C, RH=40%%, light=200lx, activity=7'));
save_png(FIG, 'fig_rule_activation.png');
% cross-check against evalfis
Yef = eval_flc(fis, xs);
printf('Rule-activation scenario crisp outputs:\n');
printf('  manual centroid : heater=%.2f fan=%.2f dimmer=%.2f\n', crispvals);
printf('  evalfis         : heater=%.2f fan=%.2f dimmer=%.2f\n', Yef);
printf('  max |diff|      : %.3f\n', max(abs(crispvals - Yef)));

% --- 5. Operational scenario table -> data/scenarios.csv -------------------
S = [ 10 60  50 1.0;   % winter night, asleep
      14 40 200 7.0;   % winter morning, awake
      22 50 600 4.0;   % comfortable day, relaxed
      33 70 800 8.0;   % hot afternoon, active
      28 85 300 3.0;   % humid evening, resting
      16 35 150 7.0;   % cold evening, active
      24 50 700 0.5;   % mild day, away
      31 25 100 1.0];  % hot dry day, asleep
labels = {'winter night asleep';'winter morning awake';'comfortable day relaxed'; ...
          'hot afternoon active';'humid evening resting';'cold evening active'; ...
          'mild day away';'hot dry day asleep'};
Yp = eval_flc(fis, S);
fid = fopen(fullfile(DAT,'scenarios.csv'),'w');
fprintf(fid,'scenario,temperature,humidity,light,activity,heater,fan,dimmer\n');
printf('\n%-26s  T  RH  lux  act | heater   fan dimmer\n','scenario');
for i = 1:rows(S)
  fprintf(fid,'%s,%g,%g,%g,%g,%.2f,%.2f,%.2f\n', labels{i}, S(i,:), Yp(i,:));
  printf('%-26s %3.0f %3.0f %4.0f %4.1f | %6.2f %5.2f %5.2f\n', labels{i}, S(i,:), Yp(i,:));
end
fclose(fid);
printf('\nWrote %s\n', fullfile(DAT,'scenarios.csv'));
printf('PART1_DONE\n');
