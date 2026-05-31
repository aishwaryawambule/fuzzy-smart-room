function Y = eval_flc(fis, X)
% EVAL_FLC  Evaluate the smart-room controller on crisp inputs.
%
%   Y = EVAL_FLC(FIS, X) maps an n-by-4 matrix of crisp inputs
%   X = [temperature humidity light activity] to an n-by-3 matrix of crisp
%   actuator commands Y = [heater fan dimmer] (all in percent), using the
%   Mamdani inference and centroid defuzzification baked into FIS.
%
%   See also: BUILD_SMARTROOM_FIS, EVALFIS.

  Y = evalfis(X, fis);
end
