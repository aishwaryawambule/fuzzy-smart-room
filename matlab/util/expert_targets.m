function [X, Ytarget, c_expert] = expert_targets(N)
% EXPERT_TARGETS  Synthetic "expert comfort" dataset for tuning the FLC.
%
%   [X, YTARGET, C_EXPERT] = EXPERT_TARGETS(N) returns N input rows X
%   (N x 4: temperature, humidity, light, activity) sampled across the
%   operating envelope, and the corresponding target actuator commands
%   YTARGET (N x 3: heater, fan, dimmer).
%
%   The targets are produced by a reference controller C_EXPERT: the
%   baseline FLC with its membership-function centres shifted to a
%   documented "ideal comfort" profile (a resident who prefers a slightly
%   warmer room, is more sensitive to humidity, and likes brighter
%   artificial light).  Because the reference differs from the baseline
%   only in MF centres -- exactly the parameters the GA tunes -- there is a
%   genuine, closable gap between the baseline FLC and the targets.
%
%   Deterministic: the input sample uses a fixed seed so the dataset is
%   reproducible.

  if nargin < 1 || isempty(N), N = 30; end
  [c0, meta] = default_centres();

  % documented per-centre shifts (length 21), grouped by variable:
  %   temperature  humidity      light          activity
  %   heater       fan           dimmer
  shift = [ -2 -2 -2,   -5 -5 -5,   +50 +50 +50,   0 -0.5 -0.5, ...
            +5 +5 +5,    0 -5 -5,   +5 +5 +5 ];
  c_expert = c0 + shift;

  % space-filling sample of the four inputs (fixed seed for reproducibility)
  rand('seed', 7);
  R = [meta.range{1}; meta.range{2}; meta.range{3}; meta.range{4}];   % 4x2
  lo = R(:,1)'; span = (R(:,2) - R(:,1))';
  X = repmat(lo, N, 1) + rand(N, 4) .* repmat(span, N, 1);

  fis_e = build_smartroom_fis(c_expert);
  Ytarget = eval_flc(fis_e, X);
end
