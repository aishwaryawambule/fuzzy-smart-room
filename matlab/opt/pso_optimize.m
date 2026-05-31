function [xbest, fbest, hist] = pso_optimize(fitnessFn, lb, ub, opts)
% PSO_OPTIMIZE  Global-best particle swarm optimisation for minimisation.
%
%   [XBEST, FBEST, HIST] = PSO_OPTIMIZE(FITNESSFN, LB, UB, OPTS)
%
%   OPTS optional fields (defaults in brackets):
%     swarm   [30]    number of particles
%     maxIter [25]    iterations
%     w0      [0.9]   initial inertia weight
%     w1      [0.4]   final inertia weight (linearly decreasing)
%     c1      [1.5]   cognitive coefficient
%     c2      [1.5]   social coefficient
%     vclamp  [0.2]   velocity clamp as a fraction of (ub-lb)
%     verbose [false]
%
%   Returns best position XBEST, best fitness FBEST, and HIST the
%   best-so-far value after each iteration (1 x maxIter).  Positions are
%   clipped to bounds; velocities are clamped.  Used as the comparison
%   optimiser against GA on the CEC'2005 functions (Part 3).

  if nargin < 4, opts = struct(); end
  D = numel(lb); lb = lb(:)'; ub = ub(:)';
  swarm   = getf(opts,'swarm',30);
  maxIter = getf(opts,'maxIter',25);
  w0      = getf(opts,'w0',0.9);
  w1      = getf(opts,'w1',0.4);
  c1      = getf(opts,'c1',1.5);
  c2      = getf(opts,'c2',1.5);
  vclamp  = getf(opts,'vclamp',0.2);
  verbose = getf(opts,'verbose',false);

  span = ub - lb;
  vmax = vclamp .* span;

  X = repmat(lb, swarm, 1) + rand(swarm, D) .* repmat(span, swarm, 1);
  V = (rand(swarm, D) - 0.5) .* repmat(2*vmax, swarm, 1);
  F = eval_pop(fitnessFn, X);
  pbest = X; pbestF = F;
  [gbestF, gi] = min(F); gbest = X(gi, :);
  hist = zeros(1, maxIter);

  for it = 1:maxIter
    w = w0 + (w1 - w0) * (it - 1) / max(1, maxIter - 1);
    r1 = rand(swarm, D); r2 = rand(swarm, D);
    V = w .* V ...
        + c1 .* r1 .* (pbest - X) ...
        + c2 .* r2 .* (repmat(gbest, swarm, 1) - X);
    V = min(max(V, -repmat(vmax, swarm, 1)), repmat(vmax, swarm, 1));   % clamp
    X = X + V;
    X = min(max(X, repmat(lb, swarm, 1)), repmat(ub, swarm, 1));        % clip
    F = eval_pop(fitnessFn, X);

    improved = F < pbestF;
    pbest(improved, :) = X(improved, :); pbestF(improved) = F(improved);
    [bF, bi] = min(pbestF);
    if bF < gbestF, gbestF = bF; gbest = pbest(bi, :); end
    hist(it) = gbestF;
    if verbose, printf('  iter %3d best=%.6g\n', it, gbestF); end
  end

  xbest = gbest; fbest = gbestF;
end

% ---------------------------------------------------------------------------
function F = eval_pop(fitnessFn, X)
  n = rows(X); F = zeros(n,1);
  for i = 1:n, F(i) = fitnessFn(X(i,:)); end
end

function v = getf(s, f, d)
  if isfield(s, f), v = s.(f); else v = d; end
end
