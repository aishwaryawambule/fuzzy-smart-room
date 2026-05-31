function f = cec_f1_sphere(x, o)
% CEC_F1_SPHERE  Shifted Sphere function (CEC'2005 F1 form, bias 0).
%   F = CEC_F1_SPHERE(X, O) with row vector X and shift O (default
%   CEC_SHIFT(numel(X))).  f(x) = sum((x - o).^2).  Unimodal, separable,
%   smooth; global minimum 0 at x = o.
  if nargin < 2 || isempty(o), o = cec_shift(numel(x)); end
  z = x - o;
  f = sum(z .^ 2);
end
