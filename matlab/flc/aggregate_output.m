function [yy, mu_agg, crisp] = aggregate_output(fis, x, o)
% AGGREGATE_OUTPUT  Manual Mamdani inference for a single output.
%
%   [YY, MU_AGG, CRISP] = AGGREGATE_OUTPUT(FIS, X, O) reproduces the
%   inference that evalfis performs for output O given the 1x4 crisp input
%   row X, returning the output universe YY, the aggregated output fuzzy set
%   MU_AGG(YY), and the centroid-defuzzified CRISP value.
%
%   For each rule:  firing strength alpha = min of the active antecedent
%   memberships (AND), times the rule weight; the consequent MF is clipped
%   at alpha (min implication); clipped sets are combined with max
%   (aggregation).  CRISP is the centroid of MU_AGG.
%
%   This is used to draw the rule-activation figure and to cross-check the
%   toolkit's evalfis result.

  rng = fis.output(o).range;
  yy = linspace(rng(1), rng(2), 501);
  mu_agg = zeros(size(yy));

  for r = 1:numel(fis.rule)
    ante = fis.rule(r).antecedent;     % 1x4 MF codes (0 = don't care)
    cons = fis.rule(r).consequent;     % 1x3 MF codes (0 = no consequent)
    m = cons(o);
    if m == 0, continue; end

    alpha = 1;
    for iv = 1:numel(ante)
      code = ante(iv);
      if code == 0, continue; end
      mu = evalmf(x(iv), fis.input(iv).mf(code).params, 'trimf');
      alpha = min(alpha, mu);
    end
    alpha = alpha * fis.rule(r).weight;
    if alpha <= 0, continue; end

    clipped = min(alpha, evalmf(yy, fis.output(o).mf(m).params, 'trimf'));
    mu_agg = max(mu_agg, clipped);
  end

  if sum(mu_agg) > 0
    crisp = sum(yy .* mu_agg) / sum(mu_agg);
  else
    crisp = mean(rng);
  end
end
