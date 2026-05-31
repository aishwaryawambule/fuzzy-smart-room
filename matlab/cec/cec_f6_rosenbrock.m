function f = cec_f6_rosenbrock(x, o)
% CEC_F6_ROSENBROCK  Shifted Rosenbrock function (CEC'2005 F6 form, bias 0).
%   F = CEC_F6_ROSENBROCK(X, O) with row vector X and shift O (default
%   CEC_SHIFT(numel(X))).  Let z = x - o + 1; then
%       f(z) = sum_{i=1}^{D-1} [ 100*(z_i^2 - z_{i+1})^2 + (z_i - 1)^2 ].
%   The +1 places the global minimum 0 at x = o.  Non-separable, with a
%   narrow curved valley that makes it much harder than the Sphere,
%   especially in higher dimensions.
  if nargin < 2 || isempty(o), o = cec_shift(numel(x)); end
  z = x - o + 1;
  zi  = z(1:end-1);
  zi1 = z(2:end);
  f = sum(100 * (zi.^2 - zi1).^2 + (zi - 1).^2);
end
