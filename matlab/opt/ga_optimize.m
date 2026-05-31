function [xbest, fbest, hist] = ga_optimize(fitnessFn, lb, ub, opts)
% GA_OPTIMIZE  Real-coded genetic algorithm for bound-constrained minimisation.
%
%   [XBEST, FBEST, HIST] = GA_OPTIMIZE(FITNESSFN, LB, UB, OPTS)
%
%   FITNESSFN  handle f(x) -> scalar, x a 1xD row vector (minimised)
%   LB, UB     1xD lower / upper bounds
%   OPTS       optional struct with fields (defaults in brackets):
%                popSize  [30]   population size
%                maxGen   [25]   number of generations
%                alpha    [0.3]  BLX-alpha crossover spread
%                pc       [0.9]  crossover probability
%                mutProb  [0.1]  per-gene mutation probability
%                mutScale [0.05] mutation sigma as fraction of (ub-lb)
%                eliteN   [2]    elites copied unchanged each generation
%                verbose  [false]
%
%   Returns the best solution XBEST, its fitness FBEST, and HIST, the
%   best-so-far fitness after each generation (1 x maxGen).
%
%   Operators: tournament-3 selection, blend-alpha (BLX-alpha) crossover,
%   Gaussian per-gene mutation, elitism, bound clipping after every operator.
%   The same routine is used to tune the FLC (Part 2) and to optimise the
%   CEC'2005 benchmarks (Part 3).

  if nargin < 4, opts = struct(); end
  D = numel(lb); lb = lb(:)'; ub = ub(:)';
  popSize  = getf(opts,'popSize',30);
  maxGen   = getf(opts,'maxGen',25);
  alpha    = getf(opts,'alpha',0.3);
  pc       = getf(opts,'pc',0.9);
  mutProb  = getf(opts,'mutProb',0.1);
  mutScale = getf(opts,'mutScale',0.05);
  eliteN   = getf(opts,'eliteN',2);
  verbose  = getf(opts,'verbose',false);
  seedX    = getf(opts,'seedX',[]);    % optional k x D rows injected into pop 0
  sigma    = mutScale .* (ub - lb);

  % --- initial population: uniform in bounds, with optional seeded rows ---
  P = repmat(lb, popSize, 1) + rand(popSize, D) .* repmat(ub - lb, popSize, 1);
  if ~isempty(seedX)
    k = min(rows(seedX), popSize);
    P(1:k, :) = min(max(seedX(1:k, :), lb), ub);   % clip seeds to bounds
  end
  F = eval_pop(fitnessFn, P);
  hist = zeros(1, maxGen);

  for g = 1:maxGen
    [F, idx] = sort(F); P = P(idx, :);     % ascending fitness (best first)
    newP = P(1:eliteN, :);                  % elitism

    while rows(newP) < popSize
      p1 = tournament(P, F);
      p2 = tournament(P, F);
      if rand < pc
        child = blx(p1, p2, alpha);
      else
        child = p1;
      end
      child = mutate(child, sigma, mutProb);
      child = min(max(child, lb), ub);      % clip to bounds
      newP = [newP; child];
    end

    P = newP(1:popSize, :);
    F = eval_pop(fitnessFn, P);
    hist(g) = min(F);
    if verbose, printf('  gen %3d  best=%.6g\n', g, hist(g)); end
  end

  [fbest, b] = min(F);
  xbest = P(b, :);
end

% ---------------------------------------------------------------------------
function F = eval_pop(fitnessFn, P)
  n = rows(P); F = zeros(n,1);
  for i = 1:n, F(i) = fitnessFn(P(i,:)); end
end

function p = tournament(P, F)
% tournament of size 3 (F assumed ascending but we don't rely on it)
  k = 3; n = rows(P);
  c = randi(n, 1, k);
  [~, w] = min(F(c));
  p = P(c(w), :);
end

function child = blx(p1, p2, alpha)
% BLX-alpha: sample each gene uniformly from an interval extended by alpha
  lo = min(p1, p2); hi = max(p1, p2); d = hi - lo;
  child = (lo - alpha.*d) + rand(size(p1)) .* ((hi + alpha.*d) - (lo - alpha.*d));
end

function child = mutate(child, sigma, mutProb)
  mask = rand(size(child)) < mutProb;
  child = child + mask .* (sigma .* randn(size(child)));
end

function v = getf(s, f, d)
  if isfield(s, f), v = s.(f); else v = d; end
end
