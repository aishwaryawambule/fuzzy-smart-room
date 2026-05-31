function fis = build_smartroom_fis(c)
% BUILD_SMARTROOM_FIS  Construct the Mamdani FLC for the assistive smart room.
%
%   FIS = BUILD_SMARTROOM_FIS()  builds the controller with the baseline
%   membership-function centres from DEFAULT_CENTRES.
%
%   FIS = BUILD_SMARTROOM_FIS(C)  builds it with a 1x21 centres vector C
%   (the GA genome).  Each triple is sorted and separated by a minimum gap
%   so the triangular membership functions are always strictly increasing
%   (a<b<c), which the fuzzy-logic-toolkit requires.
%
%   Design summary
%     Inputs  (4): temperature[0-40C] humidity[0-100%] light[0-1000lx] activity[0-10]
%     Outputs (3): heater[0-100%] fan[0-100%] dimmer[0-100%]
%     3 triangular MFs (low/med/high) per variable; Mamdani inference with
%     min implication, max aggregation and centroid defuzzification.
%     21 rules: 7 heater (temperature-driven, activity-gated),
%               7 fan (temperature + humidity, activity modulated),
%               7 dimmer (ambient light + activity).
%
%   See also: DEFAULT_CENTRES, EVAL_FLC, ADDRULE, EVALFIS.

  if nargin < 1 || isempty(c)
    c = default_centres();
  end
  [~, meta] = default_centres();
  min_gap = 1e-3;

  fis = newfis('smartroom', 'mamdani', 'min', 'max', 'min', 'max', 'centroid');

  for v = 1:numel(meta.names)
    rng = meta.range{v};
    ctr = sort(c((v-1)*3 + (1:3)));      % enforce low < med < high
    ctr = enforce_gap(ctr, min_gap);
    fis = addvar(fis, meta.kind{v}, meta.names{v}, rng);
    idx = sum(strcmp(meta.kind(1:v), meta.kind{v}));   % index within in/out group
    p = tri_params(ctr, rng);
    fis = addmf(fis, meta.kind{v}, idx, 'low',  'trimf', p(1,:));
    fis = addmf(fis, meta.kind{v}, idx, 'med',  'trimf', p(2,:));
    fis = addmf(fis, meta.kind{v}, idx, 'high', 'trimf', p(3,:));
  end

  fis = addrule(fis, rule_matrix());
end

% ---------------------------------------------------------------------------
function ctr = enforce_gap(ctr, g)
% Guarantee strictly increasing centres with at least gap g between them.
  if ctr(2) <= ctr(1) + g, ctr(2) = ctr(1) + g; end
  if ctr(3) <= ctr(2) + g, ctr(3) = ctr(2) + g; end
end

% ---------------------------------------------------------------------------
function p = tri_params(ctr, rng)
% Build three strictly-increasing triangle parameter triples from the three
% centres a<b<cc so they form a partition of unity that covers the WHOLE
% universe, including the boundaries:
%   low  : left shoulder  -- peak at a,  left foot extended below umin
%   med  : interior       -- peak at b,  feet at a and cc (shared breakpoints)
%   high : right shoulder -- peak at cc, right foot extended above umax
% Extending the outer feet beyond [umin,umax] makes the edge sets behave as
% shoulders (membership stays near 1 at the boundary), so every input has
% non-zero total membership and at least one rule always fires.
  a = ctr(1); b = ctr(2); cc = ctr(3);
  umin = rng(1); umax = rng(2);
  big = 2 * (umax - umin) + 1;          % large extension -> shoulder behaviour
  p = [umin - big,  a,  b;              % low
       a,           b,  cc;             % med
       b,           cc, umax + big];    % high
end

% ---------------------------------------------------------------------------
function R = rule_matrix()
% 21 Mamdani rules.  Columns:
%   [temperature humidity light activity | heater fan dimmer | weight connective]
% MF codes: 1=low 2=med 3=high, 0=don't-care (antecedent) / no-consequent.
% connective 1 = AND (min).
  R = [ ...
   % ---- Heater: cold rooms heated, gated by occupant activity (7) ----
    1 0 0 1   2 0 0   1 1;   %  1 cold  & asleep  -> heater med
    1 0 0 2   3 0 0   1 1;   %  2 cold  & relaxed -> heater high
    1 0 0 3   2 0 0   1 1;   %  3 cold  & active  -> heater med  (body heat helps)
    2 0 0 1   1 0 0   1 1;   %  4 mild  & asleep  -> heater low
    2 0 0 2   1 0 0   1 1;   %  5 mild  & relaxed -> heater low
    2 0 0 3   1 0 0   1 1;   %  6 mild  & active  -> heater low
    3 0 0 0   1 0 0   1 1;   %  7 warm  (any)     -> heater low
   % ---- Fan: rises with temperature and humidity; full temp x humidity cover (7) ----
    3 3 0 0   0 3 0   1 1;   %  8 hot   & humid   -> fan high
    3 2 0 0   0 3 0   1 1;   %  9 hot   & normalRH-> fan high
    3 1 0 0   0 2 0   1 1;   % 10 hot   & dry     -> fan med
    2 3 0 0   0 2 0   1 1;   % 11 mild  & humid   -> fan med
    2 2 0 0   0 1 0   1 1;   % 12 mild  & normalRH-> fan low
    2 1 0 0   0 1 0   1 1;   % 13 mild  & dry     -> fan low
    1 0 0 0   0 1 0   1 1;   % 14 cold  (any)     -> fan low
   % ---- Dimmer: dark rooms get artificial light if occupant awake (7) ----
    0 0 1 3   0 0 3   1 1;   % 15 dark  & active  -> dimmer high
    0 0 1 2   0 0 2   1 1;   % 16 dark  & relaxed -> dimmer med
    0 0 1 1   0 0 1   1 1;   % 17 dark  & asleep  -> dimmer low
    0 0 2 3   0 0 2   1 1;   % 18 dim   & active  -> dimmer med
    0 0 2 2   0 0 1   1 1;   % 19 dim   & relaxed -> dimmer low
    0 0 2 1   0 0 1   1 1;   % 20 dim   & asleep  -> dimmer low
    0 0 3 0   0 0 1   1 1;   % 21 bright (any)    -> dimmer low
  ];
end
