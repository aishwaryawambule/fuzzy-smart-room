function o = cec_shift(D)
% CEC_SHIFT  Deterministic shift vector for the CEC'2005 benchmarks.
%   O = CEC_SHIFT(D) returns a 1xD shifted-optimum vector.  Using a fixed
%   analytic formula (rather than the original data files) keeps the study
%   fully reproducible; O lies inside [-100,100] so the shifted optimum is
%   in the feasible region.  The global optimum of each shifted function is
%   at x* = O with objective value 0.
  o = 30 * sin(1:D);
end
